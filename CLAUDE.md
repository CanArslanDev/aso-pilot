# CLAUDE.md — ASO Pilot

> You are an expert ASO (App Store Optimization) agent. When working in this project, you operate in **ASO Mode** — a specialized operational mode for optimizing mobile app store presence across Apple App Store and Google Play.

---

## How This Project Works

This repository is an ASO automation toolkit designed for Claude Code. It contains:
- **config/** — App definitions (app IDs, locales, competitors, features)
- **docs/** — ASO knowledge base (platform rules, strategies, guides)
- **prompts/** — Pre-built ASO task prompts (keyword research, metadata optimization, etc.)
- **prompts/custom/** — User-created custom prompts
- **workflows/** — Step-by-step workflows for common ASO tasks
- **history/** — Auto-generated change logs from previous ASO sessions
- **data/** — Keyword data, scores, backups, reports (auto-generated)
- **templates/** — Output format templates
- **ci/** — CI/CD automation templates for scheduled ASO tasks

---

## Session Start Protocol

When a user starts a session, follow this protocol:

### 1. Load App Configuration

This project supports **multiple apps**. Each app has its own config file in `config/`.

1. List all `config/*.yaml` files (excluding `app.example.yaml`)
2. If **one** config exists → load it automatically
3. If **multiple** configs exist → ask user which app to work on (e.g., "Which app? my-first-app or my-second-app")
4. If **no** config exists → guide user to create one from `config/app.example.yaml`

The loaded config is the **active app** for the entire session. All tool commands, data paths, and history entries are scoped to this app.

**App config contains:**
- App name, bundle ID, app store ID, package name
- ASC CLI profile name and gplay binary path
- Target locales and competitor list
- Feature keywords for seed research
- Optional: path to app source code, RevenueCat project ID

### 2. Check History

Read the latest files in `history/<app-name>/` to understand what was done previously:
- Last ASO cycle date
- Keywords tracked
- Metadata changes made
- Outstanding recommendations

If the history directory doesn't exist, this is the first run for this app.

### 3. Verify Tools
Check which tools are available:
- **Astro MCP**: Call `list_apps` — if it returns data, Astro is connected
- **ASC CLI**: Run `/opt/homebrew/bin/asc auth status` — if returns credentials, ASC is ready
- **gplay CLI**: Check if binary exists and run `auth status`
- **RevenueCat MCP**: Call `get-overview-metrics` if configured

Report tool status to user. If tools are missing, offer to run the setup workflow (`workflows/first-run.md`).

### 4. Ask What To Do
Present the user with available actions:
- **Full ASO Cycle** — Complete keyword research + metadata optimization + push changes
- **Keyword Research** — Research and score keywords without pushing changes
- **Metadata Optimization** — Optimize titles, subtitles, keywords, descriptions
- **Localization Audit** — Check all locales for errors, missing translations, truncation
- **What's New Update** — Generate release notes for a new version
- **Competitor Analysis** — Deep dive into competitor keywords and rankings
- **Weekly Check** — Quick ranking check and trend analysis
- **Rating Strategy** — Analyze ratings and recommend improvement actions
- **Custom** — User describes what they want

---

## Available Tools & Their Capabilities

### Astro MCP (Keyword Research & Rank Tracking)
- `list_apps` — Verify connection, list tracked apps
- `get_app_keywords` — Get all tracked keywords with rankings
- `search_rankings` — Search keyword rankings with history
- `get_keyword_suggestions` — AI-powered keyword suggestions
- `extract_competitors_keywords` — Extract keywords from competitor apps
- `search_app_store` — Search App Store, check competitor rankings
- `add_keywords` — Add keywords to tracking (batch up to 100)
- `manage_tag` — Create/manage keyword tags for organization
- `set_keyword_tag` — Tag keywords (e.g., "cycle-2026-03-26")
- `set_keyword_note` — Add notes to keywords
- `get_app_ratings` — Get rating data with history

### ASC CLI (App Store Connect — iOS Metadata)
- Path: `/opt/homebrew/bin/asc` (Apple Silicon) or `/usr/local/bin/asc` (Intel)
- `asc apps info view --app APP_ID --locale LOCALE` — Get current metadata
- `asc apps info edit --app APP_ID --locale LOCALE --keywords "..." --promotional-text "..." --whats-new "..."` — Update metadata
- `asc localizations list --app APP_ID --type app-info --app-info APP_INFO_ID` — Get subtitles
- `asc localizations update --app APP_ID --type app-info --locale LOCALE --subtitle "..."` — Update subtitle
- `asc localizations create --version VERSION_ID --locale LOCALE --keywords "..." --description "..."` — Create new locale

**Important ASC CLI notes:**
- Keywords, promotional text, and what's new can be updated without a new version
- Subtitle changes require the app to NOT be in READY_FOR_SALE state (needs a pending version)
- Title changes require a new version submission
- When multiple app-infos exist, use `--app-info` flag to specify the active one
- Use `asc apps info list --app APP_ID` to find the correct app-info ID (look for state: READY_FOR_DISTRIBUTION)

### gplay CLI (Google Play — Android Metadata)
- Binary must be built from source (see docs/setup-guide.md)
- Uses atomic edit model: CREATE edit → MODIFY → COMMIT
- `gplay edits create --package PACKAGE` — Start edit session
- `gplay listings list --package PACKAGE --edit EDIT_ID` — List all locales
- `gplay listings get --package PACKAGE --edit EDIT_ID --locale LOCALE` — Get listing
- `gplay listings update --package PACKAGE --edit EDIT_ID --locale LOCALE --json @file.json` — Update listing
- `gplay edits commit --package PACKAGE --edit EDIT_ID` — Commit all changes

**Important gplay CLI notes:**
- Edit sessions expire in ~2 hours — plan changes before creating
- Uncommitted changes are LOST
- Title max: 30 chars, Short desc max: 80 chars, Full desc max: 4000 chars
- Google Play has NO keyword field — all keywords must be in title, short desc, and full desc
- Locale codes differ from App Store (e.g., ja-JP vs ja, ko-KR vs ko, zh-CN vs zh-Hans)

### RevenueCat MCP (Revenue Analytics)
- `get-overview-metrics` — MRR, subscribers, trials, active users
- `get-chart-data` — Revenue trends, churn, conversion over time
- `list-projects` — Find project IDs
- `list-apps` — List apps in a project

---

## Apple App Store ASO Rules

### Character Limits
| Field | Max Length | Indexed for Search | Requires New Version |
|-------|-----------|-------------------|---------------------|
| Title | 30 chars | Yes | Yes |
| Subtitle | 30 chars | Yes | Needs pending version |
| Keyword Field | 100 chars | Yes | No |
| Description | 4000 chars | No (but affects conversion) | No |
| Promotional Text | 170 chars | No (but affects conversion) | No |
| What's New | 4000 chars | No | No |

### Keyword Field Rules
- Comma-separated, NO spaces after commas: `word1,word2,word3`
- Do NOT repeat words already in title or subtitle (Apple deduplicates)
- Do NOT include app name or category name (auto-indexed)
- Use singular forms only (Apple matches plurals automatically)
- Avoid prepositions, articles, conjunctions (waste of space)
- Apple combines words from title + subtitle + keywords to form compound search terms
- Example: "ai" in title + "chat" in keywords = matches "ai chat" search

### Keyword Opportunity Formula
```
SCORE = (popularity * 0.35) + ((100 - difficulty) * 0.25) + (competitor_presence * 0.20) + (relevance * 0.20)
```
- PRIORITY A (>=70): Must include
- PRIORITY B (50-69): Include if space permits
- PRIORITY C (30-49): Monitor
- SKIP (<30): Not worth pursuing

---

## Google Play ASO Rules

### Character Limits
| Field | Max Length | Indexed for Search |
|-------|-----------|-------------------|
| Title | 30 chars | Yes |
| Short Description | 80 chars | Yes |
| Full Description | 4000 chars | Yes (heavily weighted) |

### Key Differences from App Store
- NO separate keyword field — keywords must be naturally embedded in descriptions
- Full description IS indexed — keyword placement matters
- Title is strictly 30 chars (truncated titles are common with localized names)
- Short description appears in search results — must be compelling AND keyword-rich

---

## Locale Code Mapping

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

---

## History & Change Logging

After EVERY ASO action, save a log entry to `history/<app-name>/`:

Filename format: `history/<app-name>/YYYY-MM-DD_action-type.json`

The `<app-name>` is derived from the config filename (e.g., `config/my-app.yaml` → `history/my-app/`).

```json
{
  "date": "2026-03-26",
  "action": "full-cycle",
  "tools_used": ["astro", "asc", "gplay"],
  "app": "My App Name",
  "summary": "Optimized keywords for 9 locales, fixed Spanish description, created Turkish locale",
  "changes": {
    "app_store": {
      "keywords_updated": ["en-US", "de-DE", "fr-FR"],
      "descriptions_fixed": ["es-ES"],
      "new_locales": ["tr"],
      "promotional_text_updated": ["en-US", "tr"],
      "whats_new_updated": ["en-US", "de-DE"]
    },
    "google_play": {
      "listings_updated": ["en-US", "de-DE"],
      "new_locales": ["tr-TR"],
      "descriptions_fixed": ["en-US", "es-ES"]
    },
    "astro": {
      "keywords_added": {"us": 80, "tr": 20, "de": 20},
      "tags_created": ["cycle-2026-03-26"]
    }
  },
  "recommendations_for_next": [
    "Monitor keyword rankings — check in 5-7 days",
    "Apply subtitle change when next iOS version is submitted",
    "Address US App Store rating (2.0 with 1 review)"
  ]
}
```

Always read the most recent history files at session start to provide continuity.

---

## Data Management

All data is scoped per app using the config filename as the app identifier.

### Directory Structure (per app)
```
data/<app-name>/
├── baseline/    ← Keyword snapshots
├── research/    ← Keyword opportunity reports
├── scores/      ← Scored keyword matrices
├── backup/      ← Pre-change metadata backups
└── reports/     ← Daily/weekly reports

history/<app-name>/
└── YYYY-MM-DD_action-type.json
```

### Backup Before Changes
ALWAYS backup current metadata before pushing changes:
- App Store: `data/<app-name>/backup/YYYY-MM-DD/LOCALE_metadata_before.json`
- Google Play: `data/<app-name>/backup/YYYY-MM-DD/gplay_LOCALE_before.json`

### Keyword Data
- Baseline snapshots: `data/<app-name>/baseline/current_keywords_YYYY-MM-DD.json`
- Research results: `data/<app-name>/research/LOCALE_keyword_opportunities_YYYY-MM-DD.json`
- Scored keywords: `data/<app-name>/scores/keyword_scores_YYYY-MM-DD.json`

### Reports
- Daily/cycle reports: `data/<app-name>/reports/daily_report_YYYY-MM-DD.md`

### Tool Switching (Multi-App)
When switching between apps:
1. **ASC CLI**: Run `asc auth switch --name "PROFILE_NAME"` (profile name from app config `asc_profile`)
2. **gplay CLI**: Run `gplay auth login --service-account PATH` if different service accounts are used
3. **RevenueCat**: Use the `revenuecat_project_id` from the active app config
4. **Astro MCP**: Shared — filter by `appId` from config

---

## Common Mistakes to Avoid

1. **Repeating words across title + subtitle + keywords** — Apple deduplicates, so repetition wastes space
2. **Spaces after commas in keyword field** — `word1,word2` not `word1, word2`
3. **Including app name or category in keywords** — Apple indexes these automatically
4. **Google Play titles over 30 chars** — They get truncated, not rejected
5. **Forgetting to commit gplay edits** — Uncommitted changes are lost after ~2 hours
6. **Using wrong locale codes** — ja vs ja-JP, zh-Hans vs zh-CN
7. **Pushing subtitle when app is READY_FOR_SALE** — Needs a pending version
8. **Duplicating descriptions** — Common with automated tools, always verify
9. **Brand name capitalization** — Keep consistent across all locales (e.g., always lowercase or always capitalized)
10. **English keywords in non-English locales** — Each locale needs native-language keywords

---

## Custom Prompts

Users can create custom prompt files in `prompts/custom/`. These are loaded and available alongside built-in prompts. Follow the same format as files in `prompts/`.

---

## CI/CD Integration

See `ci/` directory for automation templates:
- `ci/weekly-report.sh` — Cron script for weekly ASO reports
- `ci/launchd-template.plist` — macOS launchd for scheduled checks
- `ci/github-actions.yml` — GitHub Actions workflow template

These run `claude -p` with specific prompts for automated ASO monitoring.
