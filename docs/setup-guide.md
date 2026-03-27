# ASO Tools Setup Guide

Complete setup guide for Astro MCP, ASC CLI, gplay CLI, and RevenueCat MCP integration with Claude Code. Covers both App Store (iOS) and Google Play (Android) metadata management. Documented from a real setup session including all errors encountered and their solutions.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Astro MCP Setup](#1-astro-mcp-setup)
3. [ASC CLI Setup](#2-asc-cli-setup)
4. [gplay CLI Setup](#3-gplay-cli-setup)
5. [RevenueCat MCP Setup](#4-revenuecat-mcp-setup)
6. [Multi-Project Configuration](#5-multi-project-configuration)
7. [Verification](#6-verification)
8. [Troubleshooting Reference](#7-troubleshooting-reference)

---

## Before You Start: Required Information from the User

Collect ALL of the following before beginning setup. Missing any of these will block the process.

### Checklist

| # | Information | Where to Get It | Required For | Example |
|---|-------------|-----------------|--------------|---------|
| 1 | **App Store Connect API Key (.p8 file)** | ASC → Users & Access → Integrations → App Store Connect API → Generate Key | ASC CLI auth | `AuthKey_3X5FLNSNK8.p8` |
| 2 | **Key ID** | Same page, shown after key generation | ASC CLI auth | `3X5FLNSNK8` |
| 3 | **Issuer ID** | Same page, shown at the top | ASC CLI auth | `c38a2799-467e-463d-b549-1edb3ac8efd1` |
| 4 | **Google Play Service Account JSON** | GCP Console → IAM → Service Accounts → Create Key (JSON) | gplay CLI auth | `my-app-sa-key.json` |
| 5 | **RevenueCat V2 API Secret Key** | RC Dashboard → Project Settings → API Keys → Generate V2 | RevenueCat MCP | `sk_XXXXXXXXXXXXXXXXXXXXX` |
| 6 | **Astro macOS app running & synced** | User must open the Astro app and let it sync | Astro MCP | N/A (just confirm it's running) |
| 7 | **App name / profile name** | User decides (used to label ASC auth profiles) | ASC CLI named profiles | `"My App"`, `"My Other App"` |

### RevenueCat V2 Key Permissions

When generating the V2 key, the user must set these permissions:

| Permission | Required Level | Why |
|------------|---------------|-----|
| Overview | Read | MRR, active subscribers overview |
| Charts | Read | Revenue trends, churn, conversion charts |
| Customers | Read | Subscriber details |
| Subscriptions | Read | Trial → paid conversion, churn |
| Apps | Read | App info |
| Products | Read | Product/pricing info |
| Experiment results | Not needed | — |
| Collaborators | Not needed | — |
| Audit logs | Not needed | — |
| Integrations | Not needed | — |
| Experiments | Not needed | — |
| Virtual currencies | Not needed | — |
| Invoices | Not needed | — |
| Purchases | Not needed | — |
| Entitlements | Not needed | — |
| Offerings | Not needed | — |
| Packages | Not needed | — |
| Projects Configuration | Not needed | — |

**Rule of thumb:** Charts + Customer info + Apps + Products → all Read only. Everything else off.

### For Multi-App Setups

If the user manages multiple apps, collect the above information **per app**:

| App | ASC Key (.p8) | Key ID | Issuer ID | GPlay SA JSON | RC V2 Key |
|-----|---------------|--------|-----------|---------------|-----------|
| App 1 | `AuthKey_XXX.p8` | `XXX` | `xxx-xxx-xxx` | `app1-sa.json` | `sk_xxx` |
| App 2 | `AuthKey_YYY.p8` | `YYY` | `yyy-yyy-yyy` | `app2-sa.json` | `sk_yyy` |

Note: If both apps are under the same App Store Connect team, they share the same .p8 key, Key ID, and Issuer ID. If both Android apps are under the same Google Play developer account, they can share the same service account JSON. Only RevenueCat V2 keys differ per project.

---

## Architecture Overview

```
┌──────────────────────────────────────────────────────────────────┐
│                       Claude Code CLI                            │
│                       (local session)                            │
├────────────┬────────────────┬───────────────┬────────────────────┤
│ Astro MCP  │  ASC CLI       │  gplay CLI    │  RevenueCat MCP    │
│ (shared)   │  (named auth)  │  (SA auth)    │  (per-project)     │
│ user-level │  brew binary   │  built binary │  project-level     │
└─────┬──────┴───────┬────────┴───────┬───────┴──────────┬─────────┘
      │              │                │                  │
      ▼              ▼                ▼                  ▼
  Astro macOS    App Store       Google Play        RevenueCat
  localhost      Connect API     Developer API      Cloud API
```

| Tool | Scope | Config Location | Auth Method | Platform |
|------|-------|-----------------|-------------|----------|
| Astro MCP | User-level (shared) | `~/.claude.json` | Local app (no key needed) | iOS (App Store) |
| ASC CLI | System binary | Homebrew + System Keychain | API Key (.p8) + Named profiles | iOS (App Store) |
| gplay CLI | Built binary | Source repo + `~/.gplay/config.json` | Service Account JSON | Android (Google Play) |
| RevenueCat MCP | Project-level (separate) | `<project>/.mcp.json` | V2 API Secret Key | Both |

**Key principle:** Astro is shared across all projects (one macOS app). RevenueCat uses different API keys per project. ASC CLI uses named auth profiles to switch between apps. gplay CLI authenticates per service account and edits must be created, modified, and committed as atomic transactions.

---

## 1. Astro MCP Setup

### Prerequisites
- Astro macOS app installed, running, and synced with your app(s)
- Astro exposes a local MCP server at `http://127.0.0.1:8089/mcp`

### Installation

**Do NOT use `claude mcp add` for HTTP-type MCPs** — it has a bug where `--url` gets stored as the literal URL string instead of the actual URL value.

Edit `~/.claude.json` directly:

```json
{
  "mcpServers": {
    "astro": {
      "type": "http",
      "url": "http://127.0.0.1:8089/mcp"
    }
  }
}
```

Or use a script:

```bash
cat ~/.claude.json | python3 -c "
import sys, json
d = json.load(sys.stdin)
if 'mcpServers' not in d: d['mcpServers'] = {}
d['mcpServers']['astro'] = {
    'type': 'http',
    'url': 'http://127.0.0.1:8089/mcp'
}
json.dump(d, open('$HOME/.claude.json', 'w'), indent=2)
print('Done')
"
```

### Error: `"/" cannot be parsed as a URL against "--url"`

**Cause:** Running `claude mcp add -s user -t http astro -- --url "http://127.0.0.1:8089/mcp"` stores `--url` as the URL value instead of parsing the flag.

**Solution:** Never use `claude mcp add` for HTTP MCP servers. Edit `~/.claude.json` directly.

### Available Astro MCP Tools

Once connected, these tools become available:
- `list_apps` — List all tracked apps
- `get_app_keywords` — Get keyword rankings for an app
- `search_rankings` — Search keyword rankings by term
- `get_keyword_suggestions` — Get related keyword suggestions
- `extract_competitors_keywords` — Extract competitor keyword sets
- `search_app_store` — Search App Store for apps
- `add_keywords` — Add keywords to tracking
- `manage_tag` — Create/manage keyword tags
- `set_keyword_tag` — Assign tag to keyword
- `set_keyword_note` — Add notes to keywords
- `get_app_ratings` — Get app ratings data

### Important Notes

- Astro MCP reads from a **local SQLite database**. The macOS app must be running and synced for fresh data.
- No rate limits (local DB), but data freshness depends on Astro's sync schedule.
- Astro is set at **user level** (`~/.claude.json`) because it's shared across all projects.
- **Will NOT work with remote/scheduled Claude agents** — it requires localhost access.

---

## 2. ASC CLI Setup

### Installation

```bash
brew install asc
```

Verify:
```bash
asc --version
# Expected: 0.46.1 (or later)
```

### Error: `brew install apple/apple/asc-cli` fails

**Cause:** The tap `apple/apple/asc-cli` does not exist in Homebrew.

**Solution:** The correct package name is just `asc`:
```bash
brew install asc
```

### Authentication

You need three things from App Store Connect:
1. **API Key file** (.p8) — Download from App Store Connect → Users & Access → Integrations → App Store Connect API
2. **Key ID** — Shown after key generation (e.g., `3X5FLNSNK8`)
3. **Issuer ID** — Shown at the top of the API keys page (e.g., `c38a2799-467e-463d-b549-1edb3ac8efd1`)

Login with a named profile:

```bash
asc auth login \
  --name "My App Name" \
  --key-id "YOUR_KEY_ID" \
  --issuer-id "YOUR_ISSUER_ID" \
  --private-key ~/Downloads/AuthKey_XXXXXXXXXX.p8
```

### Error: `--key` flag not recognized

**Cause:** The flag for the .p8 file path is `--private-key`, not `--key`.

**Solution:** Use `--private-key`:
```bash
asc auth login --name "My App" --key-id "YOUR_KEY_ID" \
  --issuer-id "YOUR_ISSUER_ID" \
  --private-key ~/Downloads/AuthKey_XXXXXXXXXX.p8
```

### Error: Permission denied on .p8 file

**Cause:** The downloaded .p8 file may have overly broad permissions.

**Solution:**
```bash
chmod 600 ~/Downloads/AuthKey_XXXXXXXXXX.p8
```

### Multiple App Profiles

For managing multiple apps with different API keys, use named profiles:

```bash
# Add first app
asc auth login --name "My App" --key-id "KEY1" --issuer-id "ISSUER1" --private-key ~/path/to/key1.p8

# Add second app
asc auth login --name "My Other App" --key-id "KEY2" --issuer-id "ISSUER2" --private-key ~/path/to/key2.p8

# Switch between profiles
asc auth switch --name "My App"
asc auth switch --name "My Other App"

# Check current profile
asc auth status

# List all profiles
asc auth list
```

### Key ASC CLI Commands

```bash
# List all apps
asc apps list

# Get app metadata for a locale
asc apps info get --app-id APP_ID --locale en-US

# Update keywords (no new binary needed)
asc apps info update --app-id APP_ID --locale en-US --keywords "word1,word2,word3"

# Update subtitle (no new binary needed)
asc apps info update --app-id APP_ID --locale en-US --subtitle "New Subtitle"

# Update description (requires version-level update)
asc apps versions update --app-id APP_ID --locale en-US --description "New description..."
```

### Important Notes

- Credentials are stored in **System Keychain** (macOS) — secure by default.
- Installed at `/opt/homebrew/bin/asc` (Apple Silicon) or `/usr/local/bin/asc` (Intel).
- **Will NOT work with remote/scheduled Claude agents** — it requires local binary access.
- New Claude Code sessions may not detect ASC if PATH is not loaded. Verify with `which asc`.

---

## 3. gplay CLI Setup

### Overview

gplay CLI is a command-line tool for managing Google Play Store listings, releases, and metadata — the Android equivalent of ASC CLI. It uses the Google Play Developer API via service account authentication.

Source repository: `play-console-cli` (local build)

### Prerequisites

- **Go 1.21+** installed (`brew install go` if not present)
- **Google Cloud service account** with Google Play Developer API access
- **Service account JSON key file** downloaded

### Creating a Google Play Service Account

1. Go to **Google Play Console** → **Settings** → **API access**
2. Click **"Link"** next to Google Cloud project (or create one)
3. Click **"Create new service account"** → this opens Google Cloud Console
4. In **GCP Console** → **IAM & Admin** → **Service Accounts**:
   - Click **"Create Service Account"**
   - Name it (e.g., `play-console-api`)
   - Skip role assignment (permissions are set in Play Console, not GCP)
   - Click **"Done"**
5. Click the new service account → **"Keys"** tab → **"Add Key"** → **"Create new key"** → **JSON**
6. Download the `.json` file (e.g., `my-app-sa-key.json`)
7. Back in **Google Play Console** → **Settings** → **API access**:
   - The new service account should appear. Click **"Grant access"**
   - Under **Account permissions**, enable:
     - **"View app information and download bulk reports"** (read)
     - **"Manage store presence, pricing & distribution"** (write — required for listing updates)
     - **"Manage production releases"** (if you want to push releases)
   - Or grant **"Admin"** for full access
   - Click **"Invite user"** → **"Send invite"**

> **Critical:** Without **"Manage store presence"** permission, the CLI can read listings but cannot commit changes. This manifests as a `403 forbidden` error on `edits commit`.

### Installation (Build from Source)

gplay is not available via Homebrew. Build from the source repository:

```bash
# Clone the repository (if not already present)
git clone <repo-url> ~/Documents/GitHub/play-console-cli

# Build
cd ~/Documents/GitHub/play-console-cli
make build

# Verify
./gplay --version
# Expected: gplay version X.X.X

# (Optional) Symlink to PATH for global access
sudo ln -sf $(pwd)/gplay /usr/local/bin/gplay
```

### Error: `make build` fails with Go version error

**Cause:** Go version is older than required (1.21+).

**Solution:**
```bash
brew upgrade go
# or
brew install go
```

### Authentication

```bash
# Login with service account
./gplay auth login --service-account ~/Downloads/my-app-sa-key.json

# Check auth status
./gplay auth status
# Expected: Shows profile type "service_account" and key path
```

Auth config is stored at `~/.gplay/config.json`.

### Error: `403 forbidden` — "The caller does not have permission"

**Cause:** Service account lacks write permissions in Google Play Console.

**Solution:** Go to Google Play Console → Settings → API access → find the service account → Grant access → enable **"Manage store presence, pricing & distribution"**.

### Error: `403 forbidden` — "This edit was created by a different user"

**Cause:** An edit session was created with one service account, then you switched to a different service account and tried to commit. Edits are tied to the account that created them.

**Solution:** Create a new edit with the current service account:
```bash
./gplay edits create --package com.example.app
# Use the new edit ID for all subsequent operations
```

### Edit Workflow (Critical Concept)

Unlike ASC CLI, **gplay uses an atomic edit model**. All changes must follow this workflow:

```
CREATE edit → MODIFY listings → COMMIT edit
```

If you don't commit, **nothing is saved**. If the edit expires (default ~2 hours), all changes are lost.

```bash
# Step 1: Create an edit session
./gplay edits create --package com.example.myapp
# Returns: {"id": "18371099850865112487", "expiryTimeSeconds": "1774531385"}
# SAVE THE EDIT ID — you need it for every subsequent command

# Step 2: Modify listings (can do multiple locales)
./gplay listings update --package com.example.myapp \
  --edit EDIT_ID --locale en-US --json @listing.json

# Step 3: Validate (optional but recommended)
./gplay edits validate --package com.example.myapp --edit EDIT_ID

# Step 4: Commit (publishes all changes atomically)
./gplay edits commit --package com.example.myapp --edit EDIT_ID
```

### Listing JSON Format

```json
{
  "title": "App Title (max 30 chars)",
  "shortDescription": "Short description for search results (max 80 chars)",
  "fullDescription": "Full description shown on the store page (max 4000 chars)"
}
```

### Key gplay CLI Commands

```bash
# Create edit session (MUST do this first)
./gplay edits create --package PACKAGE_NAME

# List all listings in an edit
./gplay listings list --package PACKAGE_NAME --edit EDIT_ID

# Get a specific locale's listing
./gplay listings get --package PACKAGE_NAME --edit EDIT_ID --locale en-US

# Update a listing from JSON file
./gplay listings update --package PACKAGE_NAME --edit EDIT_ID --locale en-US \
  --json @/path/to/listing.json

# Validate edit before committing
./gplay edits validate --package PACKAGE_NAME --edit EDIT_ID

# Commit (publish) all changes
./gplay edits commit --package PACKAGE_NAME --edit EDIT_ID
```

### Google Play Character Limits

| Field | Max Length | Notes |
|-------|-----------|-------|
| Title | 30 chars | Strictly enforced — truncated titles are a common ASO bug |
| Short Description | 80 chars | Shown in search results and top of listing |
| Full Description | 4000 chars | Supports line breaks, no HTML/markdown |

### Google Play vs App Store Locale Codes

Google Play uses different locale codes than App Store:

| Language | App Store (ASC) | Google Play (gplay) |
|----------|----------------|---------------------|
| English (US) | `en-US` | `en-US` |
| German | `de-DE` | `de-DE` |
| French | `fr-FR` | `fr-FR` |
| Spanish | `es-ES` | `es-ES` |
| Portuguese (Brazil) | `pt-BR` | `pt-BR` |
| Japanese | `ja` | `ja-JP` |
| Korean | `ko` | `ko-KR` |
| Chinese (Simplified) | `zh-Hans` | `zh-CN` |
| Chinese (Traditional) | `zh-Hant` | `zh-TW` |
| Turkish | `tr` | `tr-TR` |

### Important Notes

- gplay uses an **atomic edit model** — create, modify, commit. Uncommitted changes are lost.
- Edit sessions have a **~2 hour expiry**. Plan your changes before creating an edit.
- Service account credentials are stored at `~/.gplay/config.json`.
- The binary must be **built from source** — not available via package managers.
- Google Play has **no keyword field** — ASO relies entirely on title, short description, and full description for keyword indexing.
- **Title limit is 30 chars** — significantly shorter than App Store. Plan localized titles carefully.
- Full description duplication is a common bug when using automated tools — always verify after updates.
- **Will NOT work with remote/scheduled Claude agents** — it requires local binary access.

---

## 4. RevenueCat MCP Setup

### Prerequisites

You need a **V2 API Secret Key** from RevenueCat (NOT V1).

- V1 keys start with `sk_` — these will NOT work with the MCP
- V2 keys also start with `sk_` but are generated from the V2 API keys section

**Generating a V2 key:**
1. Go to RevenueCat Dashboard → Project Settings → API Keys
2. Click "Generate new V2 secret key"
3. Set permissions (read-only is sufficient for ASO):
   - **Overview** → Read
   - **Charts** → Read
   - **Customers** → Read
   - **Subscriptions** → Read
   - **Apps** → Read
   - **Products** → Read
   - Everything else → Disabled

### Installation

RevenueCat MCP is configured at the **project level** (each project has its own API key).

Create `.mcp.json` in the project root:

```json
{
  "mcpServers": {
    "revenuecat": {
      "type": "http",
      "url": "https://mcp.revenuecat.ai/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_V2_API_KEY"
      }
    }
  }
}
```

**IMPORTANT:** Add `.mcp.json` to `.gitignore` — it contains API keys:
```bash
echo '\n# Claude MCP config (contains API keys)\n.mcp.json' >> .gitignore
```

### Error: `unable to verify the first certificate`

**Cause:** Using the wrong URL. `mcp.revenuecat.com` does not exist — DNS resolves to the local router (192.168.1.1).

**Solution:** The correct URL is:
```
https://mcp.revenuecat.ai/mcp
```

NOT ~~`https://mcp.revenuecat.com/sse`~~

### Error: `claude mcp add` stores URL incorrectly

**Cause:** Same bug as Astro — `claude mcp add -t http` parses `--url` as a flag value incorrectly for HTTP type MCPs.

**Solution:** Never use `claude mcp add` for HTTP MCP servers. Write `.mcp.json` directly.

### Error: Auth fails with V1 API key

**Cause:** RevenueCat MCP requires a V2 API secret key.

**Solution:** Generate a V2 key from RevenueCat Dashboard → Project Settings → API Keys. V1 keys (`sk_` prefix) won't authenticate with the MCP endpoint.

### Available RevenueCat MCP Tools

Key tools for ASO:
- `get-overview-metrics` — MRR, active subscribers, trial count
- `get-chart-data` — Revenue trends, subscriber trends, churn, conversion
- `get-chart-options-schema` — Available chart parameters
- `list-subscriptions` — Subscription details
- `get-app` — App configuration info
- `list-products` — Product/pricing info

### Important Notes

- RevenueCat MCP is a **remote API** — it works with both local and remote Claude agents.
- Has rate limits — batch queries where possible.
- Each project needs its own `.mcp.json` with its own V2 API key.
- The URL is `https://mcp.revenuecat.ai/mcp` (NOT revenuecat.com).

---

## 5. Multi-Project Configuration

When managing ASO for multiple apps from the same machine:

### File Structure

```
~/.claude.json                          ← User-level: Astro MCP (shared)
~/.gplay/config.json                    ← gplay CLI auth (service account)
│
├── ~/project-a/.mcp.json              ← Project-level: RevenueCat (app A key)
├── ~/project-a/.gitignore             ← Contains .mcp.json
│
├── ~/project-b/.mcp.json              ← Project-level: RevenueCat (app B key)
├── ~/project-b/.gitignore             ← Contains .mcp.json
│
├── System Keychain                     ← ASC CLI profiles (per-app auth)
│   ├── "My App" profile
│   └── "My Other App" profile
│
└── ~/play-console-cli/gplay           ← gplay CLI binary (built from source)
```

### gplay CLI with multiple apps

gplay authenticates per service account. If both apps are under the same Google Play developer account, one service account works for both. Specify the package name in each command:

```bash
# Same service account, different packages
./gplay edits create --package com.company.app1
./gplay edits create --package com.company.app2
```

If apps are under different developer accounts, switch service accounts:

```bash
./gplay auth login --service-account ~/keys/app1-sa.json
# ... work on app 1 ...

./gplay auth login --service-account ~/keys/app2-sa.json
# ... work on app 2 ...
```

### User-level config (`~/.claude.json`)

Only shared MCP servers go here:

```json
{
  "mcpServers": {
    "astro": {
      "type": "http",
      "url": "http://127.0.0.1:8089/mcp"
    }
  }
}
```

### Project-level config (`<project>/.mcp.json`)

Each project gets its own RevenueCat key:

```json
{
  "mcpServers": {
    "revenuecat": {
      "type": "http",
      "url": "https://mcp.revenuecat.ai/mcp",
      "headers": {
        "Authorization": "Bearer PROJECT_SPECIFIC_V2_KEY"
      }
    }
  }
}
```

### ASC CLI profile switching

Before running ASC commands for a specific app:

```bash
asc auth switch --name "My App"
# ... run commands for App A ...

asc auth switch --name "My Other App"
# ... run commands for App B ...
```

---

## 6. Verification

Run these checks to confirm everything is working:

### Astro MCP
Open a new Claude Code session and check the MCP status indicator:
```
Astro MCP Server — Status: ✓ connected
```
Or use an Astro MCP tool like `list_apps` to confirm data is returned.

**Prerequisite:** Astro macOS app must be running.

### ASC CLI
```bash
# Check installation
asc --version
# Expected: 0.46.1 or later

# Check auth
asc auth status
# Expected: JSON with credentials array, isDefault: true

# Test API access
asc apps list
# Expected: JSON with your app data
```

### gplay CLI
```bash
# Check installation
./gplay --version
# Expected: gplay version X.X.X

# Check auth
./gplay auth status
# Expected: Shows service_account type and key path

# Test API access (creates a temporary edit to verify permissions)
./gplay edits create --package com.example.myapp
# Expected: JSON with edit ID and expiry time
# Note: This edit will expire on its own if not committed — no cleanup needed
```

### RevenueCat MCP
Open a new Claude Code session in the project directory and check:
```
RevenueCat MCP Server — Status: ✓ connected
```
Or use `get-overview-metrics` to confirm revenue data is returned.

---

## 7. Troubleshooting Reference

| Error | Cause | Fix |
|-------|-------|-----|
| `"/" cannot be parsed as a URL against "--url"` | `claude mcp add` HTTP bug | Edit config JSON directly |
| `unable to verify the first certificate` | Wrong RevenueCat URL | Use `mcp.revenuecat.ai/mcp` |
| `--key` flag not recognized (ASC) | Wrong flag name | Use `--private-key` |
| Permission denied on .p8 | File permissions too broad | `chmod 600 <file>.p8` |
| MCP "not connected" in new session | MCPs load per-session | Open new session after config changes |
| ASC CLI "not installed" in coworker | Remote agent can't access local binary | Use local Claude Code session, not remote scheduled tasks |
| Astro fails in scheduled task | Scheduled tasks run remote | Use local `claude -p` with cron/launchd instead |
| RevenueCat auth fails | Using V1 key instead of V2 | Generate V2 key from RC dashboard |
| `brew install apple/apple/asc-cli` fails | Wrong package name | Use `brew install asc` |
| ASC CLI not found in new session | PATH not loaded | Use absolute path `/opt/homebrew/bin/asc` |
| gplay `403 forbidden` on commit | Service account lacks write permissions | Grant **"Manage store presence"** in Play Console → API access |
| gplay `403` "edit was created by different user" | Switched service accounts mid-edit | Create a new edit with the current account |
| gplay `make build` fails | Go not installed or too old | `brew install go` or `brew upgrade go` |
| gplay edit expired / changes lost | Edit sessions expire after ~2 hours | Plan all changes before creating an edit, commit promptly |
| gplay listing title truncated | Title exceeds 30 chars | Google Play enforces 30-char limit — shorten localized titles |
| gplay duplicated description | Automated tools sometimes double-paste | Always verify listing after update with `listings get` |

### Remote vs Local Agent Compatibility

| Tool | Local Session | Remote/Scheduled Agent |
|------|--------------|----------------------|
| Astro MCP | Works (localhost) | Does NOT work |
| ASC CLI | Works (local binary) | Does NOT work |
| gplay CLI | Works (local binary) | Does NOT work |
| RevenueCat MCP | Works (remote API) | Works |

**Bottom line:** ASO automation must run via local Claude Code sessions (`claude -p` or interactive), not remote scheduled tasks. Only RevenueCat MCP works remotely.
