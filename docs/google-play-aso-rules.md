# Google Play Store ASO Rules Reference

## Character Limits

| Field | Limit | Indexed |
|-------|-------|---------|
| App Title | 30 characters | Yes |
| Short Description | 80 characters | Yes |
| Full Description | 4000 characters | Yes |

## Search Indexing

### ALL Fields Are Indexed

Unlike Apple, Google Play indexes **every text field** for search:

1. **Title** -- Highest keyword weight. Most impactful field for rankings.
2. **Short Description** -- Second highest weight. Visible in search results alongside the title.
3. **Full Description** -- Indexed with lower per-word weight, but allows keyword density and long-tail coverage.

There is **no separate keywords field** on Google Play. Your keywords must live inside the title, short description, and full description.

## Title Rules

- Strictly **30 characters** maximum
- This is a hard limit -- titles exceeding 30 characters will be rejected
- Common localization issue: a title that fits in English may exceed 30 characters when translated
  - German, French, and Portuguese translations are often 20-40% longer than English
  - Always verify character counts per locale after translation
- Do not use excessive capitalization, emoji, or keyword stuffing in the title
- Google penalizes misleading or spammy titles

## Short Description

- **80 characters** maximum
- Appears directly in search results below the title
- Serves a **dual purpose**:
  1. **Keyword coverage** -- every word here is indexed
  2. **Conversion** -- users see this in search results before deciding to tap
- Write it to be both keyword-rich AND compelling to read
- Front-load the most important keywords and value proposition
- Example: "AI photo editor with filters, effects & portrait retouching tools"

## Full Description

- **4000 characters** maximum
- Fully indexed by Google's algorithm
- **Keyword density matters** but do not stuff keywords
  - Natural repetition of primary keywords 3-5 times is effective
  - Excessive repetition (keyword stuffing) triggers penalties
- Google's NLP understands synonyms and related terms to some degree
- Structure with clear paragraphs for readability
- First 1-2 sentences are critical (visible before "Read more" tap)

### Full Description Best Practices
- Include primary keywords in the first paragraph
- Use natural language -- write for humans first, algorithm second
- Cover features, benefits, and use cases
- Include relevant long-tail keyword phrases naturally
- Use line breaks and formatting for readability (Google Play supports basic formatting)
- Update the description with each version to signal freshness

## Edit Workflow

Google Play Console uses an atomic editing model:

1. **Create** -- Start a new listing edit session
2. **Modify** -- Make changes to any fields (title, descriptions, screenshots, etc.)
3. **Commit** -- Submit all changes atomically

Changes are not live until the commit step. This means:
- You can stage multiple changes before pushing them live
- If something goes wrong mid-edit, uncommitted changes are discarded
- Always verify all locale changes before committing

### API Workflow
When using the Google Play Developer API (or tools built on it):
```
1. Create an edit: POST /edits
2. Update listings: PUT /edits/{editId}/listings/{language}
3. Commit the edit: POST /edits/{editId}:commit
```

All changes within an edit are applied atomically on commit.

## Locale Codes

Google Play uses **BCP 47 language tags**, which differ from Apple's locale codes:

| Language | Google Play | Apple App Store |
|----------|-------------|-----------------|
| English (US) | `en-US` | `en-US` |
| English (UK) | `en-GB` | `en-GB` |
| German | `de-DE` | `de-DE` |
| French | `fr-FR` | `fr-FR` |
| Spanish | `es-ES` | `es-ES` |
| Japanese | `ja-JP` | `ja` |
| Korean | `ko-KR` | `ko` |
| Chinese (Simplified) | `zh-CN` | `zh-Hans` |
| Chinese (Traditional) | `zh-TW` | `zh-Hant` |
| Portuguese (Brazil) | `pt-BR` | `pt-BR` |
| Turkish | `tr-TR` | `tr` |

See `docs/locale-guide.md` for the complete mapping table.

## Google Play Specific Ranking Factors

### Algorithm Differences from Apple
- Google uses **NLP and semantic analysis** on descriptions
- Google indexes the full description, making long-tail keywords viable
- Google considers **backlinks** and web presence to some extent
- Google factors in **Android vitals** (crash rate, ANR rate, battery usage)
- Google considers **install velocity** and **uninstall rate**

### What Google Penalizes
- Keyword stuffing (unnatural repetition)
- Misleading metadata
- Excessive use of ALL CAPS
- Emoji spam in title or descriptions
- Referencing competitor app names
- Fake or incentivized reviews
- Sudden rating manipulation patterns

## Content Rating and Categories

- Category selection affects which searches surface your app
- Accurate content rating is required and affects visibility
- Tags (selected during store listing setup) influence discovery

## A/B Testing (Store Listing Experiments)

Google Play Console offers built-in A/B testing:
- Test different titles, short descriptions, full descriptions
- Test different icons and screenshots
- Google provides statistical significance indicators
- Use this to validate keyword changes before full rollout

## Update Frequency

- Google rewards apps that update regularly
- Stale listings (no updates for 6+ months) may see ranking decay
- Each update is an opportunity to refresh keywords
- "What's New" text signals active development (though indexing impact is debated)
