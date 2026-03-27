# Description Writer Prompt

Generate ASO-optimized app descriptions for both Apple App Store and Google Play across all configured locales.

---

## Step 1: Load Configuration

1. Read `config/default.yaml` for:
   - App IDs
   - Target locales
   - Feature seeds
   - Brand name and tagline
   - App category
2. Read `config/locales.yaml` for locale-specific notes
3. Read `data/keywords/` for the latest keyword research per locale (if available)
4. Read `docs/apple-aso-rules.md` and `docs/google-play-aso-rules.md` for platform rules

---

## Step 2: Gather App Features

### From Config

Use feature seeds from `config/default.yaml` as the primary feature list.

### From Keyword Research

If keyword research data exists in `data/keywords/`, extract Priority A keywords per locale. These keywords should appear naturally in the descriptions.

### From User Input

Ask the user if there are additional features or selling points not captured in config:
- Unique differentiators
- Awards or recognition
- User base size ("Trusted by 1M+ users")
- Recent major features
- Platform-specific capabilities

---

## Step 3: Generate Apple App Store Description

### Rules (Not Indexed -- Write for Humans)

Apple's description is NOT indexed for search. Its sole purpose is **conversion**: convincing users who land on your page to download.

### Structure Template

```
[Opening Hook - 1-2 sentences that capture attention and state the core value proposition]

[Feature Section - organized by category]

KEY FEATURES:
- Feature 1: Brief benefit-focused description
- Feature 2: Brief benefit-focused description
- Feature 3: Brief benefit-focused description
...

[Social Proof Section - if available]
Trusted by X users worldwide
Featured in [publication/award]
Average rating: X.X stars

[Subscription/Premium Section - if applicable]
Premium features include:
- Premium feature 1
- Premium feature 2

[Legal/Support Section]
Terms of Service: [URL]
Privacy Policy: [URL]
Support: [URL or email]
```

### Writing Guidelines

- Lead with the strongest value proposition
- Use short paragraphs and bullet points (scannable on mobile)
- Focus on benefits, not technical features ("Edit photos in seconds" not "GPU-accelerated image processing pipeline")
- Include a clear call to action
- Keep it under 4000 characters but aim for 1500-2500 (long enough to be thorough, short enough to be read)
- Match the app's brand voice

---

## Step 4: Generate Google Play Full Description

### Rules (Fully Indexed -- Write for Both Humans and Algorithm)

Google Play's full description IS indexed. Every word matters for search ranking AND conversion.

### Keyword Integration Strategy

For each locale, take the Priority A and B keywords from research data and ensure they appear naturally in the description:

- **Primary keywords** (Priority A): Should appear 3-5 times naturally throughout
- **Secondary keywords** (Priority B): Should appear 1-2 times
- **First paragraph**: Must contain the top 2-3 primary keywords
- **No keyword stuffing**: Every keyword appearance must read naturally in context

### Structure Template

```
[Opening paragraph - contains top primary keywords, states core value proposition]

[Detailed feature descriptions - each paragraph naturally incorporates relevant keywords]

[Feature 1 heading]
Description that includes related keywords naturally.

[Feature 2 heading]
Description that includes related keywords naturally.

[Feature 3 heading]
Description that includes related keywords naturally.

[Use cases section - describes scenarios, naturally includes long-tail keywords]

[Social proof / stats]

[Subscription info if applicable]

[Support links]
```

### Writing Guidelines

- First 1-2 sentences are critical (visible before "Read more")
- Include primary keywords in the opening
- Use keyword-rich headings for feature sections
- Describe use cases (these naturally contain long-tail keywords)
- Maintain a natural, readable flow despite keyword targets
- Stay under 4000 characters
- Do NOT just copy the Apple description -- Google requires keyword-rich content

---

## Step 5: Generate Google Play Short Description

### Rules (80 chars, Indexed, Visible in Search Results)

The short description serves double duty: keyword coverage and conversion in search results.

### Strategy

- Front-load the most important keyword
- Include 2-3 primary keywords
- Make it compelling to tap
- Exactly 80 characters or less

### Examples

```
en-US: "AI photo editor with filters, effects & portrait retouching tools"  (68 chars)
de-DE: "KI-Fotobearbeitung mit Filtern, Effekten & Portraet-Retusche"       (62 chars)
ja-JP: "AI写真加工アプリ - フィルター、エフェクト、ポートレート補正"             (30 chars)
```

---

## Step 6: Localization

For each configured locale, generate all descriptions following these rules:

### Apple App Store (per locale)
- Description (4000 chars max)
- Conversion-focused, not keyword-focused

### Google Play (per locale)
- Full Description (4000 chars max) -- keyword-optimized
- Short Description (80 chars max) -- keyword + conversion

### Localization Rules

1. **Write natively**, do not translate from English
2. Use locale-specific keywords from `data/keywords/{locale}.json`
3. Adapt feature emphasis to local market preferences
4. Use natural phrasing for the target language
5. Verify character counts after writing (some languages expand significantly)
6. Keep brand name in original form (unless locale convention dictates otherwise)
7. Adjust social proof to be relevant (e.g., region-specific stats if available)

---

## Step 7: Quality Review

Before outputting or pushing, verify each locale:

### Character Counts
| Field | Limit | Locale | Count | Status |
|-------|-------|--------|-------|--------|
| Apple Description | 4000 | en-US | 2150 | OK |
| Google Full Desc | 4000 | en-US | 3200 | OK |
| Google Short Desc | 80 | en-US | 68 | OK |
| Google Full Desc | 4000 | de-DE | 3850 | WARNING (close to limit) |

### Keyword Coverage (Google Play only)

For each locale, verify primary keywords appear in the full description:

| Keyword | Priority | Appearances | Status |
|---------|----------|-------------|--------|
| photo editor | A | 4 | OK |
| ai filter | A | 3 | OK |
| selfie camera | A | 2 | OK |
| beauty retouch | B | 1 | OK |
| face tune | B | 0 | MISSING -- add to description |

### Readability Check

- First paragraph is compelling and contains key value proposition
- Bullet points and structure are scannable
- No keyword stuffing (reads naturally when spoken aloud)
- Call to action is present
- Legal/support links are included

---

## Step 8: Output and Save

### Output Format

Present descriptions grouped by locale:

```
=== en-US ===

[APPLE DESCRIPTION]
...

[GOOGLE PLAY FULL DESCRIPTION]
...

[GOOGLE PLAY SHORT DESCRIPTION]
...

=== de-DE ===
...
```

### Save to Files

Save to `data/descriptions/{date}/`:
```
{date}/
  apple/
    en-US.txt
    de-DE.txt
    ja-JP.txt
    ...
  google/
    en-US-full.txt
    en-US-short.txt
    de-DE-full.txt
    de-DE-short.txt
    ...
```

### Optionally Push

If instructed to push:
- Apple: Update description per locale (requires new version)
- Google Play: Create edit, update listings per locale, commit

---

## Step 9: A/B Testing Recommendations (Google Play)

For Google Play, suggest A/B test variants:

### Short Description Variants
- Variant A: Feature-focused ("AI photo editor with 100+ filters and effects")
- Variant B: Benefit-focused ("Make every photo stunning in seconds")
- Variant C: Social-proof ("The #1 AI photo editor loved by millions")

### Full Description Variants
- Test different opening paragraphs
- Test feature order (lead with different features)
- Test with/without emoji usage

Recommend running one test at a time for 2-4 weeks with sufficient traffic for statistical significance.
