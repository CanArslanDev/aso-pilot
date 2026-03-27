# Weekly Check Workflow

A quick weekly ranking check and trend analysis. Designed to run every Monday morning, either manually or via `ci/weekly-report.sh`.

---

## Phase 1: Load Configuration and History

1. Read `config/app.yaml` to get:
   - App Store ID, Google Play package name
   - Target locales
   - Competitor list
   - RevenueCat project ID (if configured)

2. Read the most recent files in `history/` to understand:
   - Last check date
   - Previous keyword counts and rankings
   - Outstanding recommendations from last session

3. Read the most recent baseline from `data/baseline/` for comparison.

---

## Phase 2: Pull Current Keyword Rankings

Requires: **Astro MCP**

1. Call `get_app_keywords` for each tracked store/country.
2. For each keyword, record:
   - Keyword name
   - Current rank (or null)
   - Popularity score
   - Change since last baseline
3. Save as the new baseline: `data/baseline/current_keywords_YYYY-MM-DD.json`

If Astro is not connected, skip this phase and note the limitation in the report.

---

## Phase 3: Compare with Previous Baseline

Load the previous baseline and compute changes:

1. **New rankings:** Keywords that were unranked last week but have a rank now.
2. **Lost rankings:** Keywords that were ranked last week but are unranked now.
3. **Biggest gainers:** Keywords that moved up the most positions.
4. **Biggest losers:** Keywords that dropped the most positions.
5. **Stable top performers:** Keywords consistently in top 10.

Sort each category by magnitude of change.

---

## Phase 4: Identify Biggest Movers

From the comparison data, extract:

### Top 5 Gainers
| Keyword | Previous Rank | Current Rank | Change | Store |
|---------|--------------|--------------|--------|-------|

### Top 5 Losers
| Keyword | Previous Rank | Current Rank | Change | Store |
|---------|--------------|--------------|--------|-------|

### New Rankings (entered top 100 this week)
| Keyword | Current Rank | Store |
|---------|--------------|-------|

### Lost Rankings (dropped out of top 100 this week)
| Keyword | Previous Rank | Store |
|---------|---------------|-------|

---

## Phase 5: Revenue Snapshot

Requires: **RevenueCat MCP** (optional)

If RevenueCat is configured:

1. Call `get-overview-metrics` to get:
   - Current MRR
   - Active subscribers
   - Active trials
   - Active users
2. Call `get-chart-data` for the past 7 days to get:
   - Revenue trend (up/down/flat)
   - New subscribers this week
   - Churn rate
   - Trial-to-paid conversion rate
3. Compare with previous week's snapshot from history.

If RevenueCat is not connected, skip this phase and note it in the report.

---

## Phase 6: Generate Weekly Report

Create a markdown report at `data/reports/weekly_report_YYYY-MM-DD.md` using the `templates/daily-report.md` template format. The report should include:

### Executive Summary
- One paragraph: overall keyword health, notable changes, revenue trend.
- Highlight any urgent issues (major ranking drops, lost keywords).

### Keyword Performance
- Total tracked / Total ranked / Top 10 count / Top 3 count
- Week-over-week changes for each metric

### Biggest Movers
- Tables from Phase 4

### Revenue Metrics (if available)
- MRR, subscribers, trials, churn, conversion
- Week-over-week deltas

### Recommendations
Based on the data, suggest 2-5 actionable items:
- Keywords to double down on (gaining momentum)
- Keywords to investigate (losing rank)
- Metadata changes to consider
- New keyword opportunities spotted
- Competitor movements worth noting

---

## Phase 7: Save to History

1. Save the report to `data/reports/weekly_report_YYYY-MM-DD.md`.

2. Save a history entry to `history/YYYY-MM-DD_weekly-check.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "weekly-check",
  "tools_used": ["astro", "revenuecat"],
  "app_config": "config/app.yaml",
  "summary": "Weekly ranking check. X keywords tracked, Y ranked. MRR: $Z.",
  "changes": {
    "app_store": {},
    "google_play": {},
    "astro": {
      "baseline_updated": true
    }
  },
  "metrics_snapshot": {
    "keywords_tracked": 0,
    "keywords_ranked": 0,
    "keywords_top_10": 0,
    "keywords_top_3": 0,
    "new_rankings": 0,
    "lost_rankings": 0,
    "mrr": 0,
    "active_subscribers": 0,
    "active_trials": 0,
    "churn_rate": 0
  },
  "recommendations_for_next": []
}
```

---

## Completion

Present the report summary to the user. Highlight:
- Any keywords that need urgent attention (big drops)
- Quick wins (keywords close to top 10 that could be pushed with minor metadata changes)
- Whether the next step should be a full ASO cycle or targeted metadata optimization
