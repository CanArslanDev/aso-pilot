# ASO Pilot

<p align="center">
  <img src="https://img.shields.io/badge/Claude_Code-ASO_Mode-blueviolet?style=for-the-badge" alt="Claude Code">
  <img src="https://img.shields.io/badge/App_Store-iOS-blue?style=for-the-badge&logo=apple" alt="App Store">
  <img src="https://img.shields.io/badge/Google_Play-Android-green?style=for-the-badge&logo=googleplay" alt="Google Play">
  <img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" alt="License">
</p>

> Turn [Claude Code](https://claude.ai/code) into a full-featured ASO (App Store Optimization) tool for iOS and Android.

ASO Pilot is a repository-based toolkit that transforms Claude Code into an intelligent ASO agent. Open Claude Code in this directory, and it automatically enters **ASO Mode** — capable of keyword research, metadata optimization, competitor analysis, and multi-locale management across both Apple App Store and Google Play.

## Why ASO Pilot?

| Without ASO Pilot | With ASO Pilot |
|-------------------|----------------|
| Manually research keywords one by one | Automated keyword discovery + scoring across 30+ locales |
| Copy-paste metadata into App Store Connect | Push optimized metadata to both stores from terminal |
| Guess which keywords work | Data-driven scoring with popularity, difficulty, competitor presence |
| Forget what you changed last month | Full change history with rollback capability |
| Manage iOS and Android separately | Unified workflow for both platforms |
| Pay $100+/month for ASO tools | Free and open source |

## What It Does

- **Keyword Research** — Discover high-opportunity keywords using Astro MCP, score them with a weighted formula, and track rankings over time
- **Metadata Optimization** — Optimize titles, subtitles, keywords, descriptions, promotional text, and "What's New" for maximum discoverability
- **Multi-Locale Management** — Manage ASO across 30+ languages with native keyword research per locale
- **Competitor Analysis** — Track competitor keywords, find gaps, protect your advantages
- **Dual Platform** — Unified workflow for both App Store and Google Play, respecting each platform's rules
- **Revenue Correlation** — Connect ASO changes with revenue data via RevenueCat to measure impact
- **Change History** — Every action is logged with before/after snapshots for tracking and rollback
- **Automated Reporting** — Generate daily/weekly reports with ranking trends and recommendations
- **Multi-App Support** — Manage multiple apps from the same project with isolated data per app
- **CI/CD Ready** — Scheduled ASO checks via cron, launchd, or GitHub Actions

## Quick Start

### 1. Clone & Configure

```bash
git clone https://github.com/anthropics/aso-pilot.git
cd aso-pilot

# Create your app config
cp config/app.example.yaml config/my-app.yaml
# Edit with your app details (app IDs, locales, competitors, features)
```

### 2. Set Up Tools

Open Claude Code in this directory and ask it to set up:

```bash
claude
```

```
Run the first-run setup workflow
```

Claude will guide you through installing and authenticating each tool. See [docs/setup-guide.md](docs/setup-guide.md) for manual setup.

### 3. Run Your First ASO Cycle

```
Run a full ASO cycle
```

Claude will:
1. Load your app config and check tool availability
2. Research keywords per locale using Astro MCP
3. Analyze competitor keywords and find gaps
4. Score and prioritize all keywords
5. Build optimized metadata for each locale
6. Backup current metadata, push changes (with your approval)
7. Tag keywords in Astro, generate a report, log everything to history

## Available Actions

Tell Claude what you want in natural language:

| What You Say | What Happens |
|-------------|-------------|
| `Run a full ASO cycle` | Complete keyword research + optimization + push |
| `Research keywords for the US store` | Keyword discovery and scoring |
| `Optimize metadata for all locales` | Fix titles, keywords, descriptions |
| `Audit my localizations` | Find errors, truncations, missing translations |
| `Write what's new for version 2.1` | Generate release notes in all languages |
| `Analyze my competitors` | Deep competitor keyword analysis |
| `Weekly check` | Quick ranking snapshot and trend report |
| `Add Turkish locale` | Create new locale on both stores |
| `Roll back last changes` | Restore metadata from backup |
| `Show me what was done last time` | Read history and summarize |
| `Improve my rating strategy` | Rating analysis + review response plan |
| `Write descriptions for all locales` | ASO-optimized descriptions per platform |

You can also create your own prompts in `prompts/custom/` — see the [custom prompt guide](prompts/custom/README.md).

## Project Structure

```
aso-pilot/
├── CLAUDE.md                ← Master instructions (auto-loaded by Claude Code)
├── config/
│   ├── app.example.yaml     ← Template — copy and fill for each app
│   └── <app-name>.yaml      ← Your app config (git-ignored)
├── docs/
│   ├── setup-guide.md       ← Tool installation & auth guide
│   ├── apple-aso-rules.md   ← Apple App Store ASO reference
│   ├── google-play-aso-rules.md  ← Google Play ASO reference
│   ├── keyword-strategy.md  ← Scoring methodology
│   ├── locale-guide.md      ← 30+ locale codes & translation tips
│   └── competitor-analysis.md  ← Competitor framework
├── prompts/
│   ├── full-cycle.md        ← Complete ASO optimization
│   ├── keyword-research.md  ← Keyword discovery only
│   ├── localization-audit.md ← Find & fix locale issues
│   ├── whats-new-generator.md ← Release notes generator
│   ├── description-writer.md ← Description optimizer
│   ├── competitor-deep-dive.md ← Competitor analysis
│   ├── rating-strategy.md   ← Rating improvement plan
│   └── custom/              ← Your custom prompts
├── workflows/
│   ├── first-run.md         ← Initial setup wizard
│   ├── weekly-check.md      ← Weekly ranking check
│   ├── new-version.md       ← New version release flow
│   ├── new-locale.md        ← Add a new language
│   └── emergency-rollback.md ← Roll back bad changes
├── templates/               ← Report & data format templates
├── ci/
│   ├── weekly-report.sh     ← Cron script for scheduled checks
│   ├── launchd-template.plist ← macOS scheduled task
│   └── github-actions.yml   ← GitHub Actions workflow
├── data/<app-name>/         ← Auto-generated per app
│   ├── baseline/            ← Keyword snapshots
│   ├── research/            ← Keyword opportunities
│   ├── scores/              ← Scored keyword matrices
│   ├── backup/              ← Pre-change metadata backups
│   └── reports/             ← Daily/weekly reports
└── history/<app-name>/      ← Auto-generated change logs per app
```

## Supported Tools

| Tool | Platform | Purpose | Required? |
|------|----------|---------|-----------|
| [Astro](https://tryastro.app) | iOS | Keyword research & rank tracking via MCP | Recommended |
| [ASC CLI](https://github.com/nicklama/asc) | iOS | App Store Connect metadata management | Yes (for iOS) |
| [gplay CLI](https://github.com/tamtom/play-console-cli) | Android | Google Play metadata management | Yes (for Android) |
| [RevenueCat MCP](https://www.revenuecat.com/docs/tools/mcp) | Both | Revenue & subscription analytics | Optional |

ASO Pilot degrades gracefully — if a tool is unavailable, it skips those phases and works with what's available.

## Multi-App Support

Manage multiple apps from the same ASO Pilot installation:

```bash
# Create a config for each app
cp config/app.example.yaml config/my-chat-app.yaml
cp config/app.example.yaml config/my-photo-app.yaml
```

Tell Claude which app to work on:
```
Work on my-chat-app
```

Each app gets fully isolated:
- **`data/<app-name>/`** — Keywords, scores, backups, reports
- **`history/<app-name>/`** — Change logs and audit trail
- **ASC CLI** — Separate auth profile per app
- **gplay CLI** — Separate service account per app (if needed)
- **RevenueCat** — Separate project ID per app

## CI/CD Automation

### Cron (macOS/Linux)
```bash
# Weekly ASO report every Monday at 9am
0 9 * * 1 cd /path/to/aso-pilot && claude -p "Run weekly check"
```

### macOS launchd
See [`ci/launchd-template.plist`](ci/launchd-template.plist) for a ready-to-use template.

### GitHub Actions
See [`ci/github-actions.yml`](ci/github-actions.yml) — note that only RevenueCat MCP works in remote CI. Astro, ASC, and gplay require local execution.

## Documentation

| Document | Description |
|----------|-------------|
| [Setup Guide](docs/setup-guide.md) | Complete tool installation and authentication |
| [Apple ASO Rules](docs/apple-aso-rules.md) | App Store character limits, indexing rules, keyword field syntax |
| [Google Play ASO Rules](docs/google-play-aso-rules.md) | Play Store limits, full-text indexing, edit workflow |
| [Keyword Strategy](docs/keyword-strategy.md) | Scoring formula, priority categories, research methodology |
| [Locale Guide](docs/locale-guide.md) | 30+ locale codes, translation best practices |
| [Competitor Analysis](docs/competitor-analysis.md) | Gap analysis, advantage tracking, competitive framework |
| [Custom Prompts](prompts/custom/README.md) | How to create your own ASO prompts |

## Contributing

Contributions welcome! Some ideas:

- New prompt templates for specific ASO tasks
- Additional locale research strategies
- Screenshot/creative optimization workflows
- Integration with additional ASO tools
- Improved scoring algorithms

See the prompt format in `prompts/` for reference.

## License

[MIT](LICENSE)
