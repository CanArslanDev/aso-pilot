# Full ASO Optimization Cycle

This prompt drives a complete ASO optimization from data collection through implementation and reporting.

---

## Phase 0: Setup & Verification

### Load Configuration

1. Read `config/default.yaml` to get:
   - App IDs (Apple and Google Play)
   - Target locales
   - Feature seeds
   - Brand name and category
   - Competitor app IDs
2. Read `config/locales.yaml` for locale-specific overrides
3. Check `history/` for the most recent optimization report to understand baseline

### Verify Tools

Confirm access to required Astro MCP tools:
- `search_rankings`
- `get_keyword_suggestions`
- `extract_competitors_keywords`
- `get_app_keywords`
- `get_app_ratings`
- `search_app_store`
- `add_keywords`
- `set_keyword_tag`
- `set_keyword_note`
- `manage_tag`
- `list_apps`

If any tool is unavailable, stop and report which tools are missing.

### Check History

1. Read the latest file in `history/` to find:
   - Previous keyword set per locale
   - Previous rankings
   - Previous metadata
2. This establishes the baseline for measuring improvement

---

## Phase 1: Data Collection

### 1.1 Current Keyword Performance

For each configured locale:

```
For locale in config.locales:
    get_app_keywords(app_id, country=locale.country)
    search_rankings(app_id, keywords=current_keywords, country=locale.country)
```

Record:
- Current keywords and their rankings
- Keywords where ranking improved since last cycle
- Keywords where ranking dropped
- Keywords with no ranking (not in top 200)

### 1.2 Current Ratings

```
get_app_ratings(app_id, country="US")
```

For each configured competitor:
```
get_app_ratings(competitor_id, country="US")
```

### 1.3 Competitor Research

For each competitor in config:
```
extract_competitors_keywords(competitor_id, country=locale.country)
```

For primary keywords, check who ranks in the top results:
```
search_app_store(query=primary_keyword, country=locale.country)
```

### 1.4 Keyword Expansion

For each feature seed in config:
```
get_keyword_suggestions(app_id, keyword=seed, country=locale.country)
```

Collect all suggestions into a raw candidate list per locale.

---

## Phase 2: Analysis & Scoring

### 2.1 Build Keyword Matrix

For each locale, create a matrix combining:
- Current keywords + rankings
- Competitor keywords + rankings
- New keyword suggestions

### 2.2 Score All Keywords

Apply the opportunity score formula to every keyword candidate:

```
opportunity_score = (popularity × 0.35) + ((100 - difficulty) × 0.25) + (competitor_presence × 0.20) + (relevance × 0.20)
```

Assign priority:
- A: score >= 70
- B: score 50-69
- C: score 30-49
- SKIP: score < 30

### 2.3 Keyword Gap Analysis

Identify:
- **Gaps**: Keywords where 3+ competitors rank but we do not (and score >= 50)
- **Advantages**: Keywords where we rank top 5 and competitors do not
- **Drops**: Keywords where we lost ranking since last cycle
- **Wins**: Keywords where we gained ranking since last cycle

### 2.4 Locale Prioritization

Rank locales by optimization impact:
1. Locales with the most high-priority gaps
2. Locales where rating is competitive
3. Locales matching Tier 1/2 markets (see locale-guide.md)

### 2.5 Save Analysis

Save the complete keyword matrix and analysis to:
```
data/keywords/{locale}.json
data/analysis/{date}-analysis.json
```

---

## Phase 3: Metadata Optimization

### 3.1 Apple App Store Metadata

For each locale, build optimized metadata following Apple ASO rules (see `docs/apple-aso-rules.md`):

**Title (30 chars)**:
- Brand name + top 1-2 Priority A generic keywords
- Verify character count

**Subtitle (30 chars)**:
- Next best Priority A keywords
- No word overlap with title
- Verify character count

**Keywords (100 chars)**:
- Remaining Priority A and B keywords
- No spaces after commas
- No duplicates from title or subtitle
- Singular forms only
- No brand name, category name, or "app"
- Verify total character count <= 100

**Description (4000 chars)**:
- Write for conversion (not indexed)
- Highlight features and benefits
- Include social proof if available
- Clear and scannable structure

**Promotional Text (170 chars)**:
- Current value proposition or seasonal hook
- Not indexed -- pure conversion play

### 3.2 Google Play Metadata

For each locale, build optimized metadata following Google Play rules (see `docs/google-play-aso-rules.md`):

**Title (30 chars)**:
- Brand name + top generic keyword
- STRICT 30 char limit -- verify after translation
- No emoji or excessive caps

**Short Description (80 chars)**:
- Keyword-rich AND conversion-friendly
- Front-load most important terms
- Every word counts for both indexing and conversion

**Full Description (4000 chars)**:
- Include primary keywords in first paragraph
- Natural keyword density (3-5x for primary terms)
- Feature list with keyword-rich descriptions
- Call to action
- No keyword stuffing

### 3.3 Metadata Review

Before proceeding to implementation:
- Verify all character limits are respected
- Verify no keyword duplication across Apple indexed fields
- Verify all titles fit within 30 characters per locale
- Verify Google Play descriptions are keyword-rich but natural
- Compare new metadata with previous version to understand what changed

---

## Phase 4: Implementation

### 4.1 Backup Current State

Save current live metadata to history:
```
history/{date}-pre-update-backup.json
```

This backup allows rollback if needed.

### 4.2 Push App Store Changes

For each locale:
1. Update Title
2. Update Subtitle
3. Update Keywords
4. Update Description
5. Update Promotional Text (if changed)
6. Update What's New (if new version)

Note: Title, Subtitle, Keywords, and Description changes require a new app version. Promotional Text can be pushed independently.

### 4.3 Push Google Play Changes

For each locale:
1. Create a new edit
2. Update Title
3. Update Short Description
4. Update Full Description
5. Commit the edit

Remember: Google Play uses atomic edits. All changes are staged, then committed together.

### 4.4 Tag Keywords in Astro

For newly added keywords:
```
add_keywords(app_id, keywords=[new_keywords])
set_keyword_tag(app_id, keyword, tag="aso-cycle-{date}")
set_keyword_note(app_id, keyword, note="Added in {date} cycle. Priority: {A/B/C}")
```

For removed keywords:
```
set_keyword_tag(app_id, keyword, tag="removed-{date}")
set_keyword_note(app_id, keyword, note="Removed in {date} cycle. Reason: {reason}")
```

---

## Phase 5: Reporting

### 5.1 Generate Cycle Report

Create a report at `history/{date}-cycle-report.md` containing:

#### Summary
- Number of locales optimized
- Total keywords added/removed/changed
- Metadata changes summary

#### Per-Locale Details
For each locale:
- Previous vs new title
- Previous vs new subtitle / short description
- Keywords added and removed with reasons
- Top 10 keyword opportunities identified
- Gap analysis results

#### Competitor Intel
- Key competitor changes detected
- New keyword opportunities from competitors
- Rating comparison snapshot

#### Recommendations
- Keywords to watch for next cycle
- Locales that need attention
- Suggested A/B tests (Google Play)
- Seasonal adjustments for next cycle

### 5.2 Save History

Save to `history/`:
```
{date}-cycle-report.md      -- Human-readable report
{date}-keywords.json         -- Full keyword data per locale
{date}-metadata-snapshot.json -- All metadata as pushed
{date}-rankings.json         -- Rankings at time of cycle
```

### 5.3 Next Steps

Output a clear list of:
1. Expected ranking improvements and timeline (2-4 weeks for Apple, 1-2 weeks for Google)
2. When to check results
3. Any manual actions needed (e.g., submit new version for Apple changes)
4. Recommendations for the next cycle
