# Keyword Research & Scoring Methodology

## Opportunity Score Formula

Every keyword candidate is scored using a weighted formula that balances discoverability, achievability, competitive landscape, and app fit:

```
opportunity_score = (popularity × 0.35) + ((100 - difficulty) × 0.25) + (competitor_presence × 0.20) + (relevance × 0.20)
```

### Component Breakdown

| Component | Weight | Range | Description |
|-----------|--------|-------|-------------|
| **Popularity** | 0.35 | 0-100 | Search volume / traffic potential. Higher = more people search for it. |
| **100 - Difficulty** | 0.25 | 0-100 | Inverse of competition difficulty. Higher = easier to rank. |
| **Competitor Presence** | 0.20 | 0-100 | How many direct competitors rank for this term. High presence = validated demand. |
| **Relevance** | 0.20 | 0-100 | How closely the keyword matches your app's actual features and use cases. |

### Example Calculation

Keyword: "ai photo editor"
- Popularity: 72
- Difficulty: 45
- Competitor Presence: 80
- Relevance: 90

```
score = (72 × 0.35) + ((100 - 45) × 0.25) + (80 × 0.20) + (90 × 0.20)
      = 25.2 + 13.75 + 16.0 + 18.0
      = 72.95
```

Priority: **A** (score >= 70)

## Priority Categories

| Priority | Score Range | Action |
|----------|------------|--------|
| **A** | >= 70 | Must include. Use in title or subtitle if possible. |
| **B** | 50 - 69 | Should include. Use in keywords field or descriptions. |
| **C** | 30 - 49 | Nice to have. Include if space allows. |
| **SKIP** | < 30 | Do not use. Not worth the character space. |

## Sweet Spot Filter

Before scoring, apply the sweet spot filter to quickly identify promising candidates:

```
popularity > 20 AND difficulty < 60
```

Keywords that pass this filter have enough search volume to matter and low enough competition to realistically rank. Keywords that fail this filter should still be scored but are unlikely to reach Priority A.

## Research Workflow Using Astro MCP Tools

### Step 1: Seed Keywords

Start with feature-based seed keywords from your app's config:

```yaml
# From config/default.yaml
features:
  - ai chat
  - photo editing
  - filters
```

### Step 2: Get Current Rankings

Use `search_rankings` to see where you currently rank:

```
search_rankings(app_id, keyword: "photo editor", country: "US")
```

This tells you:
- Current ranking position
- Whether you're already ranking (and can improve) or not ranking at all

### Step 3: Keyword Suggestions

Use `get_keyword_suggestions` to expand your seed list:

```
get_keyword_suggestions(app_id, keyword: "photo editor", country: "US")
```

This returns related keywords with popularity and difficulty scores. Run this for each seed keyword to build a comprehensive candidate list.

### Step 4: Competitor Keyword Mining

Use `extract_competitors_keywords` to discover what competitors rank for:

```
extract_competitors_keywords(competitor_app_id, country: "US")
```

This reveals keywords you may not have considered.

### Step 5: Score and Prioritize

Apply the opportunity score formula to every candidate. Sort by score descending. Assign priority categories.

## Long-Tail Keyword Strategy

Long-tail keywords are 3+ word phrases with lower individual volume but higher conversion intent and lower difficulty.

### Why Long-Tail Matters
- Easier to rank for (lower difficulty)
- Higher conversion rate (more specific intent)
- Less competition
- Compound over time -- many long-tails add up to significant traffic

### Examples
| Head Term | Long-Tail Variant |
|-----------|-------------------|
| photo editor | photo editor for selfies |
| ai chat | ai chat assistant free |
| filter app | vintage filter camera app |

### Implementation
- **Apple**: Split long-tail phrases across fields (e.g., "vintage" in keywords, "filter" in subtitle)
- **Google Play**: Include full long-tail phrases naturally in the full description

## Competitor Keyword Gap Analysis

### Methodology

1. **Identify top 5-10 competitors** using `search_app_store` for your primary keywords
2. **Extract their keywords** using `extract_competitors_keywords` for each competitor
3. **Build a keyword matrix**: rows = keywords, columns = competitors, cells = ranking position
4. **Find gaps**:
   - Keywords where 3+ competitors rank but you do not = **high-opportunity gaps**
   - Keywords where you rank but no competitors do = **unique advantages** (defend these)
   - Keywords where competitors rank top 5 and you rank 20+ = **improvement targets**

### Gap Analysis Table Format

| Keyword | Your Rank | Comp A | Comp B | Comp C | Gap Type |
|---------|-----------|--------|--------|--------|----------|
| ai selfie | -- | #3 | #7 | #12 | High-opportunity gap |
| beauty cam | #45 | #2 | #5 | #8 | Improvement target |
| magic filter | #2 | -- | -- | -- | Unique advantage |

## Seasonal Keyword Adjustments

Some keywords have seasonal search patterns. Plan metadata updates around these:

| Season/Event | Keyword Opportunities |
|--------------|----------------------|
| New Year | "new year", "resolution", "goal tracker" |
| Valentine's Day | "love", "valentine", "romantic" |
| Back to School | "student", "study", "school" |
| Black Friday | "sale", "deal", "discount" |
| Holiday Season | "gift", "christmas", "holiday" |
| Summer | "vacation", "travel", "summer" |

### How to Handle Seasonal Keywords
- Use **promotional text** (Apple) for seasonal messaging without burning a version
- Plan Google Play description updates 2-3 weeks before seasonal peaks
- Track seasonal keyword performance year-over-year
- Don't sacrifice evergreen keywords for seasonal ones -- use supplementary space

## Brand vs Generic Keyword Balance

### Brand Keywords
- Your app name, company name, unique feature names
- Usually low difficulty (you should rank #1)
- Important to defend -- competitors may bid on your brand terms
- Keep your brand name in the title

### Generic Keywords
- Category terms, feature descriptions, use-case phrases
- Higher volume but higher difficulty
- This is where the real growth comes from
- Optimize subtitle and keywords field for generic terms

### Recommended Balance
- **Title**: Brand name + 1-2 high-value generic keywords
- **Subtitle**: Pure generic keywords (strongest ones after title)
- **Keywords field**: All generic, no brand terms (they're already in the title)

## Keyword Research Cadence

| Frequency | Activity |
|-----------|----------|
| Every release | Full keyword refresh, re-score, update metadata |
| Monthly | Check ranking changes, identify drops |
| Quarterly | Full competitor gap analysis |
| Seasonally | Add/remove seasonal keywords |
| Annually | Complete strategy review with new competitor landscape |
