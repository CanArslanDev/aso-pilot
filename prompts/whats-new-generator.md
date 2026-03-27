# What's New Generator Prompt

Generate localized "What's New" (release notes) text for all configured locales and push to both App Store and Google Play.

---

## Step 1: Load Configuration

1. Read `config/default.yaml` for app IDs and target locales
2. Read `config/locales.yaml` for locale code mappings
3. Read `docs/locale-guide.md` for locale reference

---

## Step 2: Collect Feature Input

Ask the user for the feature list. The user can provide features in any language.

### Expected Input Format

The user provides a list of changes, for example:

```
- Yeni AI sohbet ozelligi eklendi
- Fotograf filtreleri iyilestirildi
- Karanlk mod hatalari duzeltildi
- Performans iyilestirmeleri yapildi
```

Or in English:

```
- Added new AI chat feature
- Improved photo filters
- Fixed dark mode bugs
- Performance improvements
```

Or a mix of languages, bullet points, sentences, or even just keywords. The prompt handles any input format.

### If No Input Provided

If the user does not provide features, check:
1. Recent git commits for feature descriptions
2. Recent CHANGELOG or release notes files
3. Ask the user to provide the feature list

---

## Step 3: Categorize Changes

Organize the features into standard release note categories:

| Category | Icon | Description |
|----------|------|-------------|
| New | star | Brand new features |
| Improved | up arrow | Enhancements to existing features |
| Fixed | wrench | Bug fixes |
| Performance | lightning | Speed and performance improvements |

### Example Categorization

Input: "Yeni AI sohbet, filtre iyilestirmeleri, karanlik mod duzeltmesi, hiz artisi"

Categorized:
- **New**: AI chat feature
- **Improved**: Photo filters
- **Fixed**: Dark mode issues
- **Performance**: Speed improvements

---

## Step 4: Generate Localized Text

For each configured locale, generate a "What's New" text that:

1. Is written in the **target language** (not translated from English -- written natively)
2. Follows the locale's natural tone and conventions
3. Stays within the **4000 character limit** (both stores)
4. Is concise and scannable (most users skim release notes)
5. Leads with the most exciting change
6. Uses appropriate emoji sparingly (1-2 per section maximum, only if the app's brand voice supports it)

### Writing Guidelines per Platform

**Apple App Store:**
- Users see this on the app's update page
- First 2-3 lines are visible before "more" tap
- Lead with the most important change
- Be concise -- bullet points work well

**Google Play:**
- Appears in the "What's New" section
- Similar visibility rules
- Same content can be used for both platforms per locale

### Output Format per Locale

```
--- en-US ---
What's new in version X.X:

* New AI Chat: Start conversations with our intelligent assistant
* Better Filters: Enhanced photo filters with new artistic styles
* Dark Mode Fix: Resolved display issues in dark mode
* Faster Performance: App loads 30% faster

--- de-DE ---
Neu in Version X.X:

* Neuer KI-Chat: Starten Sie Gespraeche mit unserem intelligenten Assistenten
* Bessere Filter: Verbesserte Fotofilter mit neuen kuenstlerischen Stilen
* Dunkelmodus-Fix: Anzeigeprobleme im Dunkelmodus behoben
* Schnellere Leistung: App laedt 30% schneller

--- ja-JP ---
...

--- tr-TR ---
...
```

---

## Step 5: Review Before Pushing

Present all generated text for review:

1. Show each locale's text with character count
2. Highlight any locale where text approaches the 4000 character limit
3. Flag any locale where the text seems unusually long or short compared to others
4. Ask for confirmation before pushing

### Review Checklist

For each locale verify:
- [ ] Text is in the correct language
- [ ] Character count is within limits
- [ ] Most important feature is listed first
- [ ] No technical jargon that users would not understand
- [ ] Brand name is consistent
- [ ] No version-specific details that would age poorly

---

## Step 6: Push to Stores

### Apple App Store

For each locale:
1. Update the "What's New" field
2. Note: This requires a new version to be in progress in App Store Connect
3. If no version is in progress, save the text for later and notify the user

### Google Play

For each locale:
1. Create a new edit
2. Update the "What's New" / release notes field
3. Commit the edit

### Error Handling

- If a push fails for a specific locale, log the error and continue with other locales
- Report all failures at the end
- Save the generated text to file so it can be manually applied if pushes fail

---

## Step 7: Save to History

Save the generated text to `history/{date}-whats-new.json`:

```json
{
  "date": "2024-03-15",
  "version": "2.5.0",
  "features_input": "original user input text",
  "locales": {
    "en-US": {
      "text": "What's new in version 2.5.0...",
      "char_count": 245,
      "pushed_apple": true,
      "pushed_google": true
    },
    "de-DE": {
      "text": "Neu in Version 2.5.0...",
      "char_count": 278,
      "pushed_apple": true,
      "pushed_google": true
    }
  }
}
```

---

## Tips for Better Release Notes

- **Be specific**: "App loads 30% faster" is better than "Performance improvements"
- **Be user-centric**: Describe benefits, not implementation details
- **Keep it short**: 4-6 bullet points is ideal. Users do not read long release notes.
- **Skip internal changes**: Users do not care about "refactored auth service" or "updated dependencies"
- **Use consistent formatting**: Same structure across all locales
- **Update every release**: Even small updates deserve fresh release notes. "Bug fixes and improvements" is lazy and does not build trust.
