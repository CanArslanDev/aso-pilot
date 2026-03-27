# Keyword Research Prompt

Research and score keywords for all configured locales. This prompt collects keyword data and generates recommendations but does NOT push any changes to the stores.

---

## Step 1: Load Configuration

1. Read `config/default.yaml` for:
   - App IDs (Apple and Google Play)
   - Target locales
   - Feature seeds (the starting point for keyword expansion)
   - Competitor app IDs
   - Brand name
2. Read `config/locales.yaml` for locale-specific overrides or additional seeds

---

## Step 2: Gather Current State

For each configured locale:

### Current Keywords
```
get_app_keywords(app_id, country=locale.country)
```

### Current Rankings
For each current keyword:
```
search_rankings(app_id, keyword=keyword, country=locale.country)
```

Record the current ranking position for baseline comparison.

---

## Step 3: Keyword Expansion

### From Feature Seeds

For each feature seed in config, for each locale:
```
get_keyword_suggestions(app_id, keyword=seed, country=locale.country)
```

Collect all suggestions. Deduplicate across seeds.

### From Competitors

For each competitor in config, for each Tier 1 locale:
```
extract_competitors_keywords(competitor_id, country=locale.country)
```

Merge competitor keywords into the candidate list.

### From Search Discovery

For the top 5 feature seeds, check what appears in search results:
```
search_app_store(query=seed, country=locale.country)
```

Note any apps or keywords that surface which were not in the initial candidate list.

---

## Step 4: Score All Candidates

Apply the opportunity score formula to every keyword:

```
opportunity_score = (popularity × 0.35) + ((100 - difficulty) × 0.25) + (competitor_presence × 0.20) + (relevance × 0.20)
```

### Relevance Scoring

Relevance is subjective and must be assessed per keyword:
- **90-100**: Directly describes a core feature of the app
- **70-89**: Closely related to the app's purpose
- **50-69**: Tangentially related, users might find the app useful
- **30-49**: Loosely related, stretch keyword
- **0-29**: Not relevant, skip regardless of other scores

### Apply Sweet Spot Filter

Flag keywords that pass the sweet spot test:
```
popularity > 20 AND difficulty < 60
```

These are the highest-ROI candidates.

### Assign Priority

- **A**: score >= 70
- **B**: score 50-69
- **C**: score 30-49
- **SKIP**: score < 30

---

## Step 5: Gap Analysis

### Competitor Gaps

For each locale, identify keywords where:
- 3+ competitors rank in the top 50
- Your app does not rank at all (or ranks below 100)
- Opportunity score >= 50

These are high-confidence opportunities.

### Current Keyword Assessment

For each keyword you currently target, assess:
- Is it still Priority A or B? Keep it.
- Has it dropped to Priority C or SKIP? Consider replacing.
- Has difficulty increased significantly? May not be worth defending.

### Long-Tail Opportunities

From the full candidate list, identify 3+ word phrases that:
- Have popularity > 15 (lower threshold for long-tail)
- Have difficulty < 40
- Are highly relevant (relevance > 70)

---

## Step 6: Save Results

Save all data to `data/` but do NOT push any changes to stores.

### Per-Locale Keyword File

Save to `data/keywords/{locale}.json`:

```json
{
  "locale": "en-US",
  "date": "2024-03-15",
  "keywords": [
    {
      "keyword": "ai photo editor",
      "popularity": 72,
      "difficulty": 45,
      "competitor_presence": 80,
      "relevance": 90,
      "opportunity_score": 72.95,
      "priority": "A",
      "sweet_spot": true,
      "current_rank": null,
      "source": "suggestion",
      "notes": "High opportunity gap - 4 competitors rank"
    }
  ]
}
```

### Summary File

Save to `data/research/{date}-research-summary.json`:

```json
{
  "date": "2024-03-15",
  "locales_researched": ["en-US", "de-DE", "ja-JP"],
  "total_candidates_evaluated": 450,
  "priority_a_count": 28,
  "priority_b_count": 67,
  "sweet_spot_count": 42,
  "top_gaps": [],
  "top_long_tail": [],
  "recommendations": []
}
```

---

## Step 7: Generate Recommendations

Output a human-readable summary:

### Per Locale
1. **Top 10 Priority A keywords** with scores and current rank
2. **Top 5 gaps** -- keywords competitors rank for that we don't
3. **Keywords to consider dropping** -- currently targeted but low score
4. **Long-tail opportunities** -- low difficulty, decent volume

### Cross-Locale Insights
1. Keywords that are Priority A across multiple locales (universal opportunities)
2. Locale-specific opportunities (keywords only relevant in one market)
3. Locales with the most gaps (highest optimization potential)

### Action Items
1. Which keywords to add in the next ASO cycle
2. Which keywords to remove
3. Which locales need the most attention
4. Any seasonal considerations

---

## Important Notes

- This prompt is research-only. It does NOT modify store listings.
- All data is saved to `data/` for use by the full-cycle prompt or manual review.
- Run this prompt before a full-cycle to have fresh keyword data ready.
- For best results, run keyword research at least 1 week before planning metadata changes.
