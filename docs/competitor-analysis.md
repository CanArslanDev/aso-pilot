# Competitor Analysis Framework

## Overview

Competitor analysis is a core input to ASO strategy. Understanding what competitors rank for, how they position themselves, and where gaps exist directly informs your keyword and metadata decisions.

## Step 1: Identify Competitors

### Using Search-Based Discovery

Search for your primary keywords and note which apps consistently appear in the top 10:

```
search_app_store(query: "photo editor", country: "US", platform: "ios")
search_app_store(query: "ai chat", country: "US", platform: "ios")
search_app_store(query: "selfie camera", country: "US", platform: "ios")
```

### Competitor Selection Criteria

Select 5-10 competitors based on:

| Criteria | Why It Matters |
|----------|---------------|
| Overlapping keywords | They compete for the same searches |
| Similar feature set | Direct substitutes for your app |
| Similar app size/stage | Comparable ranking difficulty |
| Top performers in category | Benchmark for best practices |
| Rising apps | May signal new keyword opportunities |

### Competitor Categories

Organize competitors into tiers:

- **Direct competitors**: Same core functionality, same target audience
- **Indirect competitors**: Overlapping features but different primary purpose
- **Aspirational competitors**: Market leaders you want to learn from but may not directly compete with yet

## Step 2: Extract Competitor Keywords

Use `extract_competitors_keywords` for each identified competitor:

```
extract_competitors_keywords(app_id: "competitor_app_id", country: "US")
```

This returns the keywords each competitor is believed to rank for, with estimated rankings. Run this for all competitors in your list.

### Building the Keyword Universe

Combine all competitor keywords into a single deduplicated list. This is your "keyword universe" -- every term that is relevant in your competitive space.

## Step 3: Keyword Gap Analysis

### What They Rank For That You Don't

```
Gap = competitor_keywords - your_keywords
```

These are **opportunity gaps**. Keywords where multiple competitors rank but you do not suggest validated demand that you are missing.

#### High-Priority Gaps
- 3+ competitors rank for the keyword
- Keyword has popularity > 30
- Keyword has difficulty < 60
- Keyword is relevant to your app (relevance > 60)

#### Gap Analysis Table

| Keyword | Pop. | Diff. | Your Rank | Comp A | Comp B | Comp C | Comp D | Action |
|---------|------|-------|-----------|--------|--------|--------|--------|--------|
| beauty filter | 65 | 42 | -- | #4 | #8 | #15 | -- | Add to keywords |
| selfie cam | 58 | 38 | -- | #2 | #6 | #11 | #20 | Add to subtitle |
| portrait mode | 45 | 55 | -- | #7 | -- | #9 | #13 | Add to keywords |

## Step 4: Keyword Advantage Analysis

### What You Rank Better For

```
Advantage = keywords where your_rank < best_competitor_rank
```

These are your **unique advantages**. Protect these keywords -- do not remove them during optimization.

#### Advantage Table

| Keyword | Your Rank | Best Competitor | Gap Size | Action |
|---------|-----------|----------------|----------|--------|
| magic retouch | #1 | Comp B at #8 | +7 | Defend -- keep in title/subtitle |
| ai enhance | #3 | Comp A at #12 | +9 | Defend -- keep in keywords |

## Step 5: Competitor Metadata Audit

### What to Analyze

For each competitor, document:

#### Title Analysis
- What keywords do they prioritize in their 30-character title?
- How do they balance brand name vs generic keywords?
- Do they localize titles per market?

#### Subtitle Analysis (Apple only)
- What secondary keywords do they use?
- Do they update subtitles with each version?

#### Description Analysis
- How do they structure the description?
- What keywords appear in the first paragraph?
- How often do they repeat key terms (Google Play)?
- What conversion hooks do they use?

#### Promotional Text (Apple only)
- What messaging do they use?
- How frequently do they update it?
- Is it seasonal or static?

### Metadata Audit Template

```
Competitor: [App Name]
App ID: [ID]
Category: [Category]
Last Updated: [Date]

Title: [Full title]
  - Brand portion: [X chars]
  - Keyword portion: [Y chars]
  - Primary keywords in title: [list]

Subtitle: [Full subtitle]
  - Keywords: [list]

Description first paragraph: [Text]
  - Keywords found: [list]

Promotional text: [Text]
  - Last changed: [Date]

Notes:
  - [Any patterns, strengths, or weaknesses observed]
```

## Step 6: Rating Comparison

Pull ratings for your app and all competitors:

```
get_app_ratings(app_id: "your_app_id", country: "US")
get_app_ratings(app_id: "competitor_app_id", country: "US")
```

### Rating Comparison Table

| App | Overall Rating | Rating Count | Recent Trend |
|-----|---------------|--------------|--------------|
| Your App | 4.5 | 12,340 | Stable |
| Comp A | 4.7 | 89,200 | Improving |
| Comp B | 4.2 | 5,600 | Declining |
| Comp C | 4.6 | 34,100 | Stable |

### Rating Insights

- Apps with higher ratings AND more reviews tend to rank higher
- A competitor with a declining rating trend may be losing users -- opportunity to capture
- If your rating is significantly lower, improving it should be prioritized alongside ASO

## Step 7: Tracking Changes Over Time

### What to Track

| Metric | Frequency | Tool |
|--------|-----------|------|
| Competitor keyword rankings | Monthly | `search_rankings` |
| Competitor metadata changes | Monthly | Manual audit or diff |
| Competitor rating changes | Monthly | `get_app_ratings` |
| New competitor entries | Quarterly | `search_app_store` |
| Competitor version updates | Monthly | Store listing check |

### Change Detection Process

1. Save competitor metadata snapshots to `data/competitors/`
2. On each analysis cycle, compare current metadata with the saved snapshot
3. Flag changes: new keywords, title changes, description rewrites, rating shifts
4. Analyze: what changed and did their rankings improve?

### History File Format

```
data/competitors/
  {competitor_id}/
    metadata_2024-01.json
    metadata_2024-02.json
    keywords_2024-01.json
    keywords_2024-02.json
```

## Competitive Intelligence Workflow

### Monthly (30 minutes)
1. Run `search_rankings` for your top 20 keywords
2. Note any ranking changes for you and competitors
3. Check if any competitor updated their listing

### Quarterly (2 hours)
1. Full keyword gap analysis refresh
2. Metadata audit of top 5 competitors
3. Rating comparison update
4. New competitor scan via `search_app_store`
5. Update strategy based on findings

### Per ASO Cycle
1. Extract all competitor keywords
2. Score gaps using opportunity formula
3. Incorporate high-priority gaps into metadata
4. Document decisions in history

## Red Flags to Watch

| Signal | Meaning | Action |
|--------|---------|--------|
| Competitor suddenly ranks for your brand keywords | They may be targeting you | Strengthen brand defense |
| Multiple competitors adopt the same new keyword | Emerging trend | Research and consider adding |
| Competitor drops a keyword you both ranked for | They may have found something better | Investigate their new keywords |
| New app enters top 10 for your primary keyword | New competition | Full audit of the new entrant |
| Competitor rating drops sharply | Bad update or controversy | Opportunity to gain their users |
