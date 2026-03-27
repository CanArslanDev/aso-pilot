# First Run Setup Workflow

When a user opens Claude Code for the first time in this project, follow these steps in order.

---

## Phase 1: App Configuration

### Check for config/app.yaml

```
Read config/app.yaml
```

**If file exists:** Load it and confirm app details with the user.

**If file does not exist:**

1. Read `config/app.example.yaml` to show the user the expected format.
2. Ask the user for the required information:
   - App name
   - iOS bundle ID
   - App Store ID
   - Google Play package name
   - Primary category
   - Target locales
   - Competitors (name + App Store ID)
   - Feature keywords (used as research seeds)
   - Optional: RevenueCat project ID, subscription tiers, source code path
3. Create `config/app.yaml` with the provided values.
4. Confirm the file was created and remind the user it is git-ignored.

---

## Phase 2: Tool Availability Checks

Run all four checks and report a summary table at the end.

### 2a. Astro MCP

**Check:** Read `~/.claude.json` and look for an `astro` entry under `mcpServers`.

**If present:** Call `list_apps` to verify the connection is live. If it returns data, Astro is ready.

**If missing or connection fails:**

1. Tell the user to install the Astro macOS app from https://tryastro.app and open it.
2. Once the app is running and synced, add the MCP config to `~/.claude.json`:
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
3. Important: Do NOT use `claude mcp add` for HTTP-type MCPs. Edit the JSON directly.
4. Tell the user to restart Claude Code after the config change.

### 2b. ASC CLI (App Store Connect)

**Check:** Run `/opt/homebrew/bin/asc --version` (Apple Silicon) or `/usr/local/bin/asc --version` (Intel).

**If binary exists:** Run `asc auth status` to check authentication.

- If authenticated: ASC is ready. Note the active profile name.
- If not authenticated: Guide the user through auth setup (see below).

**If binary does not exist:**

1. Install via Homebrew:
   ```bash
   brew install asc
   ```
2. Verify installation:
   ```bash
   asc --version
   ```

**Auth setup (if needed):**

1. Ask the user for:
   - API Key file (.p8) path — downloaded from App Store Connect > Users & Access > Integrations
   - Key ID (e.g., `3X5FLNSNK8`)
   - Issuer ID (e.g., `c38a2799-467e-463d-b549-1edb3ac8efd1`)
   - Profile name (e.g., the app name)
2. Run:
   ```bash
   asc auth login \
     --name "PROFILE_NAME" \
     --key-id "KEY_ID" \
     --issuer-id "ISSUER_ID" \
     --private-key /path/to/AuthKey_XXXXXXXXXX.p8
   ```
3. Verify with `asc auth status`.
4. Quick test: `asc apps list` should return app data.

### 2c. gplay CLI (Google Play)

**Check:** Look for the gplay binary at the path specified in `config/app.yaml` (`gplay_binary` field). If not configured, check common locations: `./gplay`, `/usr/local/bin/gplay`, `~/Documents/GitHub/play-console-cli/gplay`.

**If binary exists:** Run `<path>/gplay auth status` to check authentication.

- If authenticated: gplay is ready.
- If not authenticated: Guide the user through auth setup (see below).

**If binary does not exist:**

1. Confirm the user has Go 1.21+ installed:
   ```bash
   go version
   ```
   If not: `brew install go`.
2. Clone or locate the play-console-cli repository.
3. Build:
   ```bash
   cd ~/Documents/GitHub/play-console-cli
   make build
   ```
4. Verify: `./gplay --version`
5. Optionally symlink for global access:
   ```bash
   sudo ln -sf $(pwd)/gplay /usr/local/bin/gplay
   ```

**Auth setup (if needed):**

1. Ask the user for the Google Play service account JSON file path.
2. Run:
   ```bash
   <gplay_path> auth login --service-account /path/to/service-account.json
   ```
3. Verify with `<gplay_path> auth status`.
4. Quick test: Create a temporary edit to verify API access:
   ```bash
   <gplay_path> edits create --package <package_name>
   ```
   This edit will expire on its own if not committed.

### 2d. RevenueCat MCP

**Check:** Read `.mcp.json` in the project root and look for a `revenuecat` entry.

**If present:** Call `get-overview-metrics` to verify the connection. If it returns data, RevenueCat is ready.

**If missing or connection fails:**

1. Ask the user for a RevenueCat V2 API Secret Key.
   - Generated from: RC Dashboard > Project Settings > API Keys > Generate V2 secret key
   - Required permissions: Overview (Read), Charts (Read), Customers (Read), Subscriptions (Read), Apps (Read), Products (Read)
2. Create `.mcp.json` in the project root:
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
3. Ensure `.mcp.json` is in `.gitignore`:
   ```bash
   echo '\n# Claude MCP config (contains API keys)\n.mcp.json' >> .gitignore
   ```
4. Tell the user to restart Claude Code for the MCP to connect.

### Tool Status Summary

After all checks, present a summary:

```
Tool Status:
  Astro MCP      ✓ Connected (X apps tracked)    OR    ✗ Not configured
  ASC CLI        ✓ Authenticated (profile: "...")  OR    ✗ Not installed / not authenticated
  gplay CLI      ✓ Authenticated                   OR    ✗ Not installed / not authenticated
  RevenueCat MCP ✓ Connected                       OR    ✗ Not configured / optional
```

If any tool is missing, ask the user if they want to set it up now or skip it.

---

## Phase 3: Verification

Run a quick integration test for each connected tool:

1. **Astro:** `list_apps` — confirm the target app appears.
2. **ASC:** `asc apps info view --app APP_STORE_ID --locale en-US` — confirm metadata is returned.
3. **gplay:** `<gplay_path> edits create --package PACKAGE_NAME` — confirm edit session is created (it will expire on its own).
4. **RevenueCat:** `get-overview-metrics` — confirm revenue data is returned.

Report results. If any tool fails, refer the user to `docs/setup-guide.md` for detailed troubleshooting.

---

## Phase 4: Initial Keyword Baseline

If Astro is connected:

1. Call `get_app_keywords` for the target app across all configured stores.
2. Save the baseline to `data/baseline/current_keywords_YYYY-MM-DD.json` with:
   - Keyword name
   - Current rank (or null if not ranked)
   - Popularity score
   - Store/country
3. Report summary:
   - Total keywords tracked
   - Keywords with rankings
   - Top 10 keywords by rank
   - Keywords losing rank (if any previous baseline exists)

If Astro is not connected, skip this phase and note that keyword tracking requires Astro.

---

## Phase 5: Save First History Entry

Create the first history entry at `history/YYYY-MM-DD_first-run.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "first-run",
  "tools_used": ["list of tools that were configured"],
  "app_config": "config/app.yaml",
  "summary": "Initial setup completed. Tools configured: ...",
  "changes": {
    "app_store": {},
    "google_play": {},
    "astro": {
      "baseline_captured": true,
      "keywords_tracked": 0
    }
  },
  "metrics_snapshot": {
    "keywords_tracked": 0,
    "keywords_ranked": 0
  },
  "recommendations_for_next": [
    "Run a full ASO cycle to optimize metadata",
    "Add competitors to Astro for keyword gap analysis",
    "Review keyword baseline in 5-7 days for ranking changes"
  ]
}
```

---

## Completion

Tell the user:
- Setup is complete
- Which tools are ready and which are missing
- Recommend running a full ASO cycle or keyword research as the next step
- Refer to `docs/setup-guide.md` if they need to revisit any tool setup later
