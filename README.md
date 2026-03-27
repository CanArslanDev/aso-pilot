# ASO Pilot

> Turn Claude Code into a full-featured ASO (App Store Optimization) tool for iOS and Android.

ASO Pilot is a repository-based toolkit that transforms Claude Code into an intelligent ASO agent. Open Claude Code in this directory, and it automatically enters ASO Mode — capable of keyword research, metadata optimization, competitor analysis, and multi-locale management across both Apple App Store and Google Play.

## What It Does

- **Keyword Research** — Discover high-opportunity keywords using Astro MCP, score them, and track rankings
- **Metadata Optimization** — Optimize titles, subtitles, keywords, descriptions for maximum discoverability
- **Multi-Locale Management** — Manage ASO across 30+ languages with locale-specific strategies
- **Competitor Analysis** — Track competitor keywords, find gaps, protect advantages
- **Google Play & App Store** — Unified workflow for both platforms with platform-specific rules
- **Revenue Integration** — Correlate ASO changes with revenue data via RevenueCat
- **Change History** — Every change is logged, so you can track what worked and roll back what didn't
- **Automated Reporting** — Generate daily/weekly ASO reports with ranking trends

## Quick Start

### 1. Clone & Configure

```bash
git clone https://github.com/yourusername/aso-pilot.git
cd aso-pilot

# Create your app config
cp config/app.example.yaml config/app.yaml
# Edit config/app.yaml with your app details
```

### 2. Set Up Tools

Open Claude Code in this directory:
```bash
claude
```

Then say:
```
Run the first-run setup workflow
```

Claude will walk you through setting up Astro MCP, ASC CLI, gplay CLI, and RevenueCat MCP.

### 3. Run Your First ASO Cycle

```
Run a full ASO cycle
```

Claude will:
1. Read your app config
2. Check tool availability
3. Research keywords per locale
4. Analyze competitors
5. Optimize metadata
6. Push changes (with your approval)
7. Log everything to history/

## Available Commands

Just tell Claude what you want in natural language:

| What You Say | What Happens |
|-------------|-------------|
| "Run a full ASO cycle" | Complete keyword research + optimization + push |
| "Research keywords for the US store" | Keyword discovery and scoring |
| "Optimize metadata for all locales" | Fix titles, keywords, descriptions |
| "Audit my localizations" | Find errors, truncations, missing translations |
| "Write what's new for version 2.1" | Generate release notes in all languages |
| "Analyze my competitors" | Deep competitor keyword analysis |
| "Weekly check" | Quick ranking snapshot and trend report |
| "Add Turkish locale" | Create new locale for both stores |
| "Roll back last changes" | Restore metadata from backup |
| "Show me what was done last time" | Read history and summarize |

## Project Structure

```
aso-pilot/
├── CLAUDE.md              ← Master instructions (auto-loaded by Claude Code)
├── config/                ← App configuration
│   ├── app.example.yaml   ← Template — copy to app.yaml
│   └── app.yaml           ← Your app config (git-ignored)
├── docs/                  ← ASO knowledge base
├── prompts/               ← Pre-built ASO task prompts
│   └── custom/            ← Your custom prompts
├── workflows/             ← Step-by-step workflows
├── history/               ← Auto-generated change logs
├── data/                  ← Keywords, scores, backups, reports
├── templates/             ← Output format templates
└── ci/                    ← CI/CD automation templates
```

## Supported Tools

| Tool | Platform | Purpose | Required? |
|------|----------|---------|-----------|
| [Astro](https://astro.app) | iOS | Keyword research & rank tracking | Recommended |
| [ASC CLI](https://github.com/nicklama/asc) | iOS | App Store Connect metadata management | Yes (for iOS) |
| [gplay CLI](https://github.com/tamtom/play-console-cli) | Android | Google Play metadata management | Yes (for Android) |
| [RevenueCat MCP](https://www.revenuecat.com) | Both | Revenue & subscription analytics | Optional |

ASO Pilot degrades gracefully — if a tool is unavailable, it skips those phases and works with what's available.

## Multi-App Support

Create separate config files for each app:

```bash
cp config/app.example.yaml config/my-first-app.yaml
cp config/app.example.yaml config/my-second-app.yaml
```

Then tell Claude: "Work on my-first-app" or "Switch to my-second-app"

Each app gets its own isolated:
- `data/<app-name>/` — Keywords, scores, backups, reports
- `history/<app-name>/` — Change logs and audit trail
- ASC CLI profile (via named auth)
- gplay CLI service account (via auth switch)
- RevenueCat project ID (in the app config)

## Contributing

PRs welcome! See the prompt format in `prompts/` for adding new ASO workflows.

## License

MIT
