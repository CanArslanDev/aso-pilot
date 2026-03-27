# Competitor Deep Dive

A thorough competitor analysis across all target locales to identify keyword gaps, ranking opportunities, and competitive positioning.

---

## Phase 1: Load Configuration

1. Read `config/app.yaml` to get:
   - Competitor list (name + App Store ID)
   - Target locales
   - Feature keywords
   - App Store ID (for comparison)

2. Read the most recent history entry to understand current keyword state.

3. Read any previous competitor analysis reports in `data/reports/` for trend comparison.

---

## Phase 2: Competitor Keyword Extraction

Requires: **Astro MCP**

For each competitor in the config:

1. Call `extract_competitors_keywords` with the competitor's App Store ID.
   - Do this for each target store/country if the tool supports it.
   - Record all keywords the competitor ranks for.

2. Call `search_app_store` with the competitor's name to verify their current listing details.

3. Call `get_app_ratings` for the competitor (if supported) to get their rating data.

4. Build a keyword profile per competitor:
   - Total keywords ranked
   - Keywords in top 10
   - Keywords in top 3
   - High-popularity keywords (>60)
   - Keywords shared with our app
   - Keywords unique to this competitor

---

## Phase 3: Keyword Gap Analysis

Compare our tracked keywords against each competitor's keyword set:

### Keywords They Have, We Do Not

For each locale, identify keywords where:
- The competitor ranks in the top 50
- We either do not rank or rank worse than position 50
- The keyword has popularity >= 40

Score these gap keywords using the standard formula:
```
SCORE = (popularity * 0.35) + ((100 - difficulty) * 0.25) + (competitor_presence * 0.20) + (relevance * 0.20)
```

### Keywords We Have, They Do Not

Identify our competitive advantages:
- Keywords where we rank in the top 20 and competitors do not rank at all
- These are defensive keywords to protect

### Keywords Where We Outrank Them

- Keywords where we rank higher than all competitors
- Indicates areas of strength

### Keywords Where They Outrank Us

- Keywords where at least one competitor ranks significantly higher (10+ positions)
- High-priority improvement targets

---

## Phase 4: Rating Comparison

For each competitor, collect:

| Competitor | Rating | Total Reviews | Recent Trend | Store |
|------------|--------|---------------|--------------|-------|
| Our App | X.X | N | up/down/flat | XX |
| Competitor 1 | X.X | N | up/down/flat | XX |

Analyze:
- Are competitors' ratings significantly higher? This affects conversion and indirectly affects rankings.
- Any competitor with a sharp rating drop? This is an opportunity.
- Rating velocity: who is getting more reviews recently?

---

## Phase 5: Competitive Landscape Report

Generate a comprehensive report with these sections:

### Executive Summary
- Overall competitive position (strong/moderate/weak)
- Biggest threats
- Biggest opportunities

### Competitor Profiles

For each competitor:
```
### [Competitor Name]
- App Store ID: XXXX
- Rating: X.X (N reviews)
- Keywords tracked: N | Ranked: N | Top 10: N
- Overlap with our keywords: N%
- Unique keywords we should consider: [list top 5]
- Their strongest keywords: [list top 5 by rank]
```

### Keyword Gap Opportunities

Sorted by score, top 20:

| Keyword | Popularity | Difficulty | Competitor Rank | Our Rank | Score | Priority |
|---------|-----------|------------|-----------------|----------|-------|----------|

### Defensive Keywords

Our top 10 unique advantages (keywords we rank for that competitors do not):

| Keyword | Our Rank | Popularity | Notes |
|---------|----------|------------|-------|

### Head-to-Head Rankings

For the top 20 most popular shared keywords:

| Keyword | Popularity | Our Rank | Comp 1 | Comp 2 | Comp 3 | Winner |
|---------|-----------|----------|--------|--------|--------|--------|

---

## Phase 6: Recommendations

Based on the analysis, generate actionable recommendations:

1. **Quick wins**: Gap keywords with high popularity and low difficulty that can be added to metadata immediately.
2. **Strategic targets**: High-value keywords where competitors dominate but we could compete with metadata changes.
3. **Defensive actions**: Keywords where competitors are closing in on our positions.
4. **New keyword opportunities**: Terms discovered through competitor analysis that are not yet tracked.
5. **Locale-specific insights**: Opportunities unique to specific markets.

---

## Phase 7: Save Results

1. Save the full report to `data/reports/competitor_analysis_YYYY-MM-DD.md`.

2. Save keyword gap data to `data/research/competitor_gaps_YYYY-MM-DD.json`.

3. Save a history entry to `history/YYYY-MM-DD_competitor-analysis.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "competitor-analysis",
  "tools_used": ["astro"],
  "app_config": "config/app.yaml",
  "summary": "Analyzed N competitors across N stores. Found N keyword gap opportunities.",
  "changes": {
    "app_store": {},
    "google_play": {},
    "astro": {}
  },
  "metrics_snapshot": {
    "keywords_tracked": 0,
    "keywords_ranked": 0,
    "competitor_overlap_pct": 0,
    "gap_opportunities_found": 0
  },
  "recommendations_for_next": []
}
```

4. If strong gap keywords were found, offer to:
   - Add them to Astro tracking immediately
   - Run a metadata optimization workflow to incorporate them
