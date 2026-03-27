# Custom Prompts

This directory holds user-created ASO prompts. Claude will discover and offer these alongside built-in prompts during the session start protocol.

---

## File Format

Custom prompts are markdown files (`.md`) with a clear phase-based structure. Each file represents one ASO task or workflow.

### Required Sections

```markdown
# Prompt Title

Brief description of what this prompt does and when to use it.

---

## Phase 1: [Name]

Steps for the first phase. Be specific about:
- What data to load
- Which tools to use
- What decisions to make

## Phase 2: [Name]

Steps for the next phase.

## Phase N: Save Results

Always end with saving results to history/ and any relevant data files.
```

---

## How Phases Work

Each phase is a logical unit of work. Claude executes them sequentially and reports progress between phases. Design phases so that:

- Each phase has a clear input and output.
- Phases that require user decisions should pause and ask before proceeding.
- The final phase should always log results to `history/`.

---

## Available Tool References

Use these in your prompts to indicate which tools a phase needs:

| Reference | Tool | Usage |
|-----------|------|-------|
| `Astro MCP` | Keyword research, rank tracking | `list_apps`, `get_app_keywords`, `search_rankings`, `get_keyword_suggestions`, `extract_competitors_keywords`, `add_keywords` |
| `ASC CLI` | App Store metadata management | `asc apps info view`, `asc apps info edit`, `asc localizations create/update` |
| `gplay CLI` | Google Play metadata management | `gplay edits create/commit`, `gplay listings get/update` |
| `RevenueCat MCP` | Revenue analytics | `get-overview-metrics`, `get-chart-data` |

---

## Referencing Config Values

In your prompts, reference config values by their YAML path:

- `config/app.yaml → app_name` — The app's display name
- `config/app.yaml → app_store_id` — Apple App Store ID
- `config/app.yaml → gplay_package` — Google Play package name
- `config/app.yaml → locales` — List of target locales
- `config/app.yaml → competitors` — Competitor list with App Store IDs
- `config/app.yaml → features` — Feature keyword seeds
- `config/app.yaml → gplay_binary` — Path to gplay CLI binary
- `config/app.yaml → asc_profile` — ASC CLI auth profile name
- `config/app.yaml → revenuecat_project_id` — RevenueCat project ID

Example usage in a prompt:
```markdown
## Phase 1: Load Data
Read `config/app.yaml` and extract the competitor list.
For each competitor, call `extract_competitors_keywords` using their `app_store_id`.
```

---

## Example Custom Prompt

```markdown
# Screenshot Keyword Audit

Check that App Store screenshots contain relevant keywords in their captions,
aligned with the current keyword strategy.

---

## Phase 1: Load Current Keywords

Read the most recent keyword scores from `data/scores/`.
Filter to Priority A and B keywords for each locale.

## Phase 2: Review Screenshots

For each locale in `config/app.yaml → locales`:
1. Ask the user if they have screenshot caption text available.
2. Compare caption text against the priority keyword list.
3. Identify keywords missing from screenshot captions.

## Phase 3: Recommendations

For each locale, recommend caption changes that incorporate high-priority
keywords without sounding unnatural.

## Phase 4: Save Results

Save the audit report to `data/reports/screenshot_audit_YYYY-MM-DD.md`.
Save a history entry to `history/YYYY-MM-DD_custom.json`.
```

---

## Tips

- Keep prompts focused on a single task. For multi-step workflows, use `workflows/` instead.
- Always include a "Save Results" phase — history continuity is important.
- Mark optional tools clearly: "Requires: Astro MCP (optional: RevenueCat MCP)".
- If a prompt needs user input mid-execution, say so explicitly: "Ask the user to provide X before proceeding."
