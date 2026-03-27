# Locale Management Guide

## Locale Code Mapping

### Complete Reference Table

| Language | Apple App Store | Google Play | Notes |
|----------|----------------|-------------|-------|
| English (US) | `en-US` | `en-US` | Default locale for both |
| English (UK) | `en-GB` | `en-GB` | |
| English (Australia) | `en-AU` | `en-AU` | |
| English (Canada) | `en-CA` | `en-CA` | |
| German | `de-DE` | `de-DE` | Translations run ~30% longer |
| French | `fr-FR` | `fr-FR` | Translations run ~20% longer |
| French (Canada) | `fr-CA` | `fr-CA` | Different from France French |
| Spanish (Spain) | `es-ES` | `es-ES` | |
| Spanish (Mexico) | `es-MX` | `es-419` | Google uses `es-419` for Latin America |
| Portuguese (Brazil) | `pt-BR` | `pt-BR` | |
| Portuguese (Portugal) | `pt-PT` | `pt-PT` | |
| Italian | `it` | `it-IT` | Apple omits region |
| Dutch | `nl-NL` | `nl-NL` | |
| Russian | `ru` | `ru-RU` | Apple omits region |
| Japanese | `ja` | `ja-JP` | Apple omits region |
| Korean | `ko` | `ko-KR` | Apple omits region |
| Chinese (Simplified) | `zh-Hans` | `zh-CN` | Different code format entirely |
| Chinese (Traditional) | `zh-Hant` | `zh-TW` | Different code format entirely |
| Thai | `th` | `th` | |
| Vietnamese | `vi` | `vi` | |
| Indonesian | `id` | `id` | |
| Malay | `ms` | `ms` | |
| Turkish | `tr` | `tr-TR` | |
| Arabic | `ar-SA` | `ar` | RTL language |
| Hebrew | `he` | `iw` | Google uses legacy code `iw` |
| Hindi | `hi` | `hi-IN` | |
| Polish | `pl` | `pl-PL` | |
| Czech | `cs` | `cs-CZ` | |
| Swedish | `sv` | `sv-SE` | |
| Norwegian | `no` | `no-NO` | |
| Danish | `da` | `da-DK` | |
| Finnish | `fi` | `fi-FI` | |
| Greek | `el` | `el-GR` | |
| Hungarian | `hu` | `hu-HU` | |
| Romanian | `ro` | `ro` | |
| Ukrainian | `uk` | `uk` | |

## Priority Locale Tiers

Prioritize locales by market size, revenue potential, and competition landscape:

### Tier 1 -- Must Have
Highest revenue markets. Optimize with full keyword research and native review.

| Locale | Market | Rationale |
|--------|--------|-----------|
| en-US | United States | Largest single app market |
| ja / ja-JP | Japan | #2 revenue market, unique search behavior |
| en-GB | United Kingdom | High ARPU, English variant |
| de-DE | Germany | Largest European market |
| ko / ko-KR | South Korea | High mobile spend |
| zh-Hans / zh-CN | China (Simplified) | Massive volume (Apple only, Google blocked) |

### Tier 2 -- High Value
Strong revenue with good ROI on localization effort.

| Locale | Market |
|--------|--------|
| fr-FR | France |
| es-ES | Spain |
| es-MX / es-419 | Latin America |
| pt-BR | Brazil |
| it / it-IT | Italy |
| zh-Hant / zh-TW | Taiwan |
| ru / ru-RU | Russia |

### Tier 3 -- Growth Markets
Lower current revenue but growing rapidly.

| Locale | Market |
|--------|--------|
| tr / tr-TR | Turkey |
| ar-SA / ar | Arabic markets |
| hi / hi-IN | India |
| id | Indonesia |
| th | Thailand |
| vi | Vietnam |
| pl / pl-PL | Poland |

### Tier 4 -- Long Tail
Smaller markets. Localize if resources allow.

All remaining locales from the mapping table (Nordics, Czech, Hungarian, etc.)

## Translation Best Practices

### Do NOT Just Translate English Keywords

This is the single most common ASO localization mistake. Translation and keyword optimization are different activities.

**Wrong approach:**
1. Research keywords in English
2. Translate those keywords to German
3. Use translated keywords in the German locale

**Correct approach:**
1. Research keywords directly in German using German search data
2. Identify what German users actually search for
3. Use those native keywords in the German locale

### Why This Matters

- Users in different markets search differently
- Direct translations often miss the most popular local search terms
- Cultural context changes which features matter
- Local competitors target different keywords

### Example

English seed: "photo editor"
- German direct translation: "Fotobearbeitung" (technically correct but low search volume)
- What Germans actually search: "Bildbearbeitung", "Foto bearbeiten", "Bilder bearbeiten"
- The most popular term might not be the literal translation

## Common Localization Mistakes

### 1. English Keywords in Non-English Locales
- **Problem**: Leaving English keywords in the German, French, or Japanese keyword fields
- **Impact**: Wasted character space. Users in those markets rarely search in English.
- **Exception**: Some English tech terms are universal (e.g., "AI", "GPS", "WiFi"). Use data to verify.

### 2. Title Truncation
- **Problem**: A title that fits 30 characters in English exceeds the limit after translation
- **Impact**: Rejected metadata or ugly truncation
- **Solution**: Always verify character counts post-translation. Budget 20-25 characters for the English title to leave room for longer translations.

### 3. Wrong Character Encoding
- **Problem**: Special characters (umlauts, CJK characters, Arabic script) get corrupted
- **Impact**: Broken display, rejected metadata, poor user experience
- **Solution**: Always use UTF-8 encoding. Test rendering on actual devices.

### 4. Brand Name Translation
- **Problem**: Translating or transliterating the brand name when it should stay in English
- **Impact**: Brand recognition loss, inconsistent identity
- **Solution**: Keep brand names in their original form unless there is a well-established local version. Exception: CJK markets often benefit from a phonetic transliteration alongside the original.

### 5. Duplicate Content Across Locales
- **Problem**: Copy-pasting the English description to all locales
- **Impact**: Missed ranking opportunity in every non-English market. Google and Apple detect this.
- **Solution**: Every locale should have unique, natively written content.

### 6. Ignoring RTL Languages
- **Problem**: Not testing Arabic/Hebrew metadata display
- **Impact**: Broken layout, poor readability
- **Solution**: Test RTL rendering. Ensure descriptions read naturally right-to-left.

### 7. Missing Locale Fields
- **Problem**: Leaving promotional text, what's new, or short description empty in some locales
- **Impact**: Missed conversion opportunity, incomplete store listing
- **Solution**: Fill all fields for all active locales.

## How to Add a New Locale

### Apple App Store

1. Open App Store Connect
2. Navigate to your app > App Store > select version
3. In the sidebar, click the language dropdown > "Add Language"
4. Select the locale
5. Fill in all fields: Title, Subtitle, Keywords, Description, Promotional Text, What's New
6. Upload locale-specific screenshots (or reuse default)
7. Save and submit with the next version

### Google Play

1. Open Google Play Console
2. Navigate to your app > Store presence > Main store listing
3. Click "Manage translations" > "Add language"
4. Select the locale
5. Fill in: Title, Short Description, Full Description
6. Upload locale-specific screenshots (or reuse default)
7. Create an edit, make changes, commit

### Locale Addition Checklist

- [ ] Keyword research completed in the target language
- [ ] Title fits within 30 characters
- [ ] All text fields filled (no empty fields)
- [ ] Screenshots localized (or default verified to be acceptable)
- [ ] Character encoding verified
- [ ] RTL handling tested (if applicable)
- [ ] Brand name handling decided (translate, transliterate, or keep)
- [ ] Competitor analysis done in the target market
- [ ] Native speaker review of all text

## Keyword Research Per Locale

### Process

For each locale you optimize:

1. **Start with feature seeds** -- Use your app's features, not English keywords, as the starting point
2. **Research in-locale** -- Use `get_keyword_suggestions` with the target country code
3. **Check competitor keywords** -- Use `extract_competitors_keywords` on local competitors (not just global ones)
4. **Score independently** -- Apply the opportunity score formula using locale-specific data
5. **Validate with native speakers** -- Automated tools miss nuance. Have a native speaker review the final keyword set.

### Per-Locale Keyword Matrix

Maintain a separate keyword matrix for each locale:

```
data/keywords/
  en-US.json
  de-DE.json
  ja-JP.json
  ko-KR.json
  ...
```

Each file contains the scored keyword list specific to that locale. Do not share keyword lists across locales.

### Characters That Count Differently

Be aware that character counting works differently across scripts:
- CJK characters (Chinese, Japanese, Korean) are typically 1 character but may be counted differently by some tools
- Arabic/Hebrew characters with diacritics may count as multiple characters
- Emoji count as 1-2 characters depending on the platform
- Always use the platform's own character counter as the source of truth
