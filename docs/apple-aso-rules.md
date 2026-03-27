# Apple App Store ASO Rules Reference

## Character Limits

| Field | Limit | Indexed | Requires New Version |
|-------|-------|---------|---------------------|
| App Name (Title) | 30 characters | Yes | Yes |
| Subtitle | 30 characters | Yes | Yes |
| Keywords | 100 characters | Yes | Yes |
| Description | 4000 characters | No | Yes |
| Promotional Text | 170 characters | No | No (live edit) |
| What's New | 4000 characters | No | Yes |

## Search Indexing

### Indexed Fields (Affect Search Rankings)

Only three fields contribute to App Store search indexing:

1. **Title (App Name)** -- Strongest weight. Keywords here have the highest impact on rankings.
2. **Subtitle** -- Second strongest weight. Use for your next most important keywords.
3. **Keywords Field** -- Third weight. A hidden 100-character field visible only in App Store Connect.

### NOT Indexed Fields

These fields do NOT affect search rankings:

- **Description** -- Used for conversion only. Write for humans, not the algorithm.
- **Promotional Text** -- Not indexed. Used for seasonal messaging, A/B testing conversion copy.
- **What's New** -- Not indexed. Describes version changes.

## Keywords Field Rules

### Formatting
- Separate keywords with commas, **no spaces after commas**
  - Correct: `photo,editor,filter,collage`
  - Wrong: `photo, editor, filter, collage` (wastes characters on spaces)
- Do not use the `#` symbol or any special characters
- No need to include plurals -- Apple indexes singular and plural forms

### Deduplication Rules
- **Never repeat words across Title + Subtitle + Keywords**. Apple combines all three fields for indexing.
  - If your title is "PhotoMagic - Best Editor", do NOT put "photo", "editor", or "best" in the keywords field
- Each unique word only needs to appear once across all three fields
- Duplicates waste precious character space

### Word Forms
- Use **singular forms** only. Apple handles plural matching automatically.
  - Use `photo` not `photos`
  - Use `filter` not `filters`
- Do not include common stop words (the, a, an, and, or, of, etc.)

### Prohibited Content
- Do not include your app name (already indexed from the title)
- Do not include your category name (Apple indexes it automatically)
- Do not include the word "app" or "free"
- Do not include competitor brand names (violates guidelines, risk of rejection)
- Do not include irrelevant or misleading terms

## Compound Search Terms

Apple's search algorithm combines individual words from **all three indexed fields** to form compound search terms. This is a powerful feature.

### How It Works

If your metadata contains these words across any indexed fields:
- Title: `PhotoMagic`
- Subtitle: `Camera Filter Editor`
- Keywords: `selfie,portrait,beauty,retouch,enhance`

Apple can match searches for:
- "photo filter" (combining title + subtitle)
- "camera retouch" (combining subtitle + keywords)
- "beauty editor" (combining keywords + subtitle)
- "selfie filter" (combining keywords + subtitle)

### Strategy
- Split compound keywords across fields to maximize combinations
- Example: Instead of using "photo editor" as a phrase, put "photo" in one field and "editor" in another. You get both individual matches AND the compound match.
- Think in terms of individual word building blocks, not phrases

## Version-Dependent vs Live Updates

### Requires a New App Version
- App Name (Title)
- Subtitle
- Keywords field
- Description
- What's New
- Screenshots
- App Preview videos

### Can Be Updated Anytime (No New Version Needed)
- **Promotional Text** -- Edit freely at any time
- App price and availability
- In-app purchase metadata

## Promotional Text Best Practices

Since promotional text is the only conversion-facing field you can update without a new version:

- Use it for **seasonal messaging** ("Spring Sale - 50% off Premium!")
- Use it for **event-driven updates** ("Now with World Cup 2024 stickers!")
- Use it for **social proof** ("Loved by 2M+ photographers worldwide")
- Use it for **A/B testing** different value propositions
- Keep it fresh -- stale promotional text signals an unmaintained app
- First ~90 characters are most visible (above the fold on most devices)

## Localization Indexing

### Independent Locale Indexing
- Each locale is **completely independent** in Apple's search index
- English (US) keywords do NOT carry over to English (UK), German, French, or any other locale
- You must optimize each locale separately

### Cross-Locale Exceptions
- English (US) keywords are indexed in: English (US), English (UK), English (Australia), and English (Canada)
- Spanish (Mexico) keywords also apply to Spanish (Spain) and vice versa in some cases
- Beyond these exceptions, there is NO cross-locale keyword inheritance

### Locale-Specific Optimization
- Research keywords **in the target language** using native search behavior
- Do not simply translate English keywords -- users in different markets search differently
- Consider local competitors, cultural references, and regional terminology
- Some markets (Japan, Korea, China) have fundamentally different search patterns

## App Store Connect Workflow

1. Create a new version in App Store Connect
2. Update Title, Subtitle, Keywords, Description, What's New per locale
3. Upload new screenshots/previews if needed
4. Submit for review
5. After approval, changes go live with the new version
6. Promotional text can be updated independently at any time

## Ranking Factors Beyond Keywords

While this document focuses on metadata, keep in mind that Apple's algorithm also considers:
- Download velocity (recent installs)
- Ratings and reviews (volume and recency)
- Update frequency
- Retention and engagement metrics
- Crash rate
- App completeness (all metadata fields filled, all device screenshots)
