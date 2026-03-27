# Localization Audit Prompt

Audit all configured locales across both App Store and Google Play. Identify issues, generate a fix report, and optionally push corrections.

---

## Step 1: Load Configuration

1. Read `config/default.yaml` for app IDs and target locales
2. Read `config/locales.yaml` for expected locale settings
3. Read `docs/locale-guide.md` for locale code mappings

---

## Step 2: Collect Current Metadata

For each configured locale, pull current live metadata from both stores:

### Apple App Store
Collect per locale:
- Title
- Subtitle
- Keywords
- Description
- Promotional Text
- What's New

### Google Play
Collect per locale:
- Title
- Short Description
- Full Description

---

## Step 3: Run Audit Checks

### Check 1: Title Truncation

For each locale:
- Verify title length <= 30 characters
- Flag any title that is exactly 30 characters (may have been truncated from a longer string)
- Flag any title that appears cut off mid-word

**Output format:**
```
[TRUNCATION] de-DE: Title "KI-Fotobearbeitung und Verbes..." is 31 chars (limit: 30)
[WARNING] fr-FR: Title is exactly 30 chars - verify not truncated
[OK] en-US: Title is 24 chars
```

### Check 2: Wrong Language Keywords

For each non-English locale, check:
- Are there English words in the keywords field that are not universally used tech terms?
- Is the title in the correct language?
- Is the description in the correct language?

Allowed English terms in non-English locales: "AI", "GPS", "WiFi", "Bluetooth", "USB", "PDF", "URL", "app", "ok", and established English loanwords specific to each language.

**Output format:**
```
[WRONG_LANG] de-DE: Keywords contain English word "beautiful" - should use German equivalent
[OK] de-DE: Title is in German
[WRONG_LANG] ja-JP: Description appears to be in English, not Japanese
```

### Check 3: Duplicate Descriptions

Check if any locale has the same description as another locale (copy-paste localization):
- Compare description text across locales
- Flag locales with identical or near-identical descriptions to the English version
- Allow exception for en-US / en-GB / en-AU / en-CA sharing content

**Output format:**
```
[DUPLICATE] fr-FR: Full description is identical to en-US (not localized)
[DUPLICATE] de-DE: Short description matches en-US verbatim
[OK] ja-JP: Description is uniquely localized
```

### Check 4: Brand Casing Issues

For each locale:
- Verify the brand name appears with consistent casing
- Check title, subtitle, description, and promotional text
- Flag any locale where the brand name is lowercased, ALL CAPS, or differently formatted

**Output format:**
```
[CASING] de-DE: Brand appears as "photomagic" in description (should be "PhotoMagic")
[CASING] ar-SA: Brand transliterated inconsistently across title and description
[OK] en-US: Brand casing consistent
```

### Check 5: Missing Locales

Compare configured locales against what is actually live in each store:
- Flag locales in config that have no store listing
- Flag locales in the store that are not in config (unexpected)

**Output format:**
```
[MISSING] ko-KR: Configured but no App Store listing found
[UNEXPECTED] nl-NL: Has Google Play listing but not in config
[OK] en-US: Present in both stores
```

### Check 6: Missing Fields

For each locale, check that all fields are populated:

Apple App Store:
- [ ] Title
- [ ] Subtitle
- [ ] Keywords
- [ ] Description
- [ ] Promotional Text
- [ ] What's New

Google Play:
- [ ] Title
- [ ] Short Description
- [ ] Full Description

**Output format:**
```
[EMPTY] de-DE (Apple): Promotional Text is empty
[EMPTY] ja-JP (Apple): What's New is empty
[EMPTY] tr-TR (Google): Short Description is empty
[OK] en-US: All fields populated
```

### Check 7: Keyword Deduplication (Apple)

For each Apple locale, verify:
- No words from the title appear in the keywords field
- No words from the subtitle appear in the keywords field
- No duplicate words within the keywords field itself

**Output format:**
```
[KEYWORD_DUP] en-US: Word "editor" appears in both title and keywords field
[KEYWORD_DUP] de-DE: Word "foto" appears in both subtitle and keywords
[OK] ja-JP: No keyword duplication
```

### Check 8: Keyword Field Formatting (Apple)

For each Apple locale:
- Check for spaces after commas (wastes characters)
- Check for trailing commas
- Check for empty entries between commas
- Check for prohibited content (brand name, category name, "app", "free")

**Output format:**
```
[FORMAT] en-US: Keywords have spaces after commas - wastes 8 characters
[FORMAT] de-DE: Trailing comma in keywords field
[FORMAT] fr-FR: Keywords contain brand name "PhotoMagic" (already indexed from title)
[OK] ja-JP: Keywords field properly formatted
```

### Check 9: Character Encoding

For each locale:
- Check for mojibake (corrupted characters)
- Check for missing diacritics (e.g., "uber" instead of "uber")
- Check for wrong quote marks or apostrophes

**Output format:**
```
[ENCODING] de-DE: Description contains "Ã¼" instead of "u" (encoding corruption)
[ENCODING] fr-FR: Missing accent in "editeur" (should be "editeur")
[OK] en-US: No encoding issues
```

---

## Step 4: Generate Audit Report

Save the complete audit report to `data/audits/{date}-localization-audit.md`.

### Report Structure

```markdown
# Localization Audit Report - {date}

## Summary
- Locales audited: {count}
- Issues found: {count}
- Critical issues: {count}
- Warnings: {count}

## Issues by Severity

### Critical (Must Fix)
- [List all TRUNCATION, WRONG_LANG, DUPLICATE, ENCODING issues]

### Important (Should Fix)
- [List all EMPTY, KEYWORD_DUP, FORMAT issues]

### Advisory (Nice to Fix)
- [List all CASING, WARNING issues]

## Issues by Locale
[Group all issues under their locale heading]

## Recommended Fixes
[For each issue, provide the specific fix with before/after text]
```

---

## Step 5: Optionally Push Fixes

If instructed to push fixes, proceed with caution:

### Auto-Fixable Issues
These can be fixed automatically:
- Keyword field formatting (remove spaces after commas, trailing commas)
- Keyword deduplication (remove duplicated words from keywords field)
- Missing promotional text (generate and push)

### Manual Review Required
These need human review before pushing:
- Title truncation (need to decide how to shorten)
- Wrong language content (need proper translation)
- Duplicate descriptions (need actual localization)
- Encoding issues (need to identify correct characters)

### Fix Workflow

1. Create backup: save current state to `history/{date}-pre-audit-fix-backup.json`
2. Apply auto-fixes
3. List manual fixes with recommendations
4. Push auto-fixes (Apple changes require new version; Google Play via edit-commit)
5. Report what was fixed and what still needs manual attention

---

## Step 6: Schedule Follow-Up

Output recommendations for next audit:
- When to re-audit (suggest 1 month for critical issues, 3 months for stable locales)
- Which locales need the most attention
- Whether any new locales should be added
- Whether any underperforming locales should be reconsidered
