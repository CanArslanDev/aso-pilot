# New Version Release Workflow

Generate and push "What's New" text and optionally update promotional text and keywords for a new app version release.

---

## Phase 1: Gather Release Information

Ask the user for:

1. **Version number** (e.g., `2.5.0`)
2. **Feature list** — What is new or changed in this version. Ask for:
   - New features
   - Improvements
   - Bug fixes
   - Any removed features
3. **Tone preference** (optional): professional, casual, enthusiastic, minimal. Default: match existing "What's New" tone from previous versions.
4. **Stores to update**: App Store, Google Play, or both. Default: both.
5. **Update promotional text?** (yes/no) — If new features are significant enough to highlight.
6. **Update keywords?** (yes/no) — If new features suggest new keyword opportunities.

---

## Phase 2: Generate "What's New" Text

### Load Context

1. Read `config/app.yaml` to get target locales.
2. Read previous "What's New" text for tone reference:
   - App Store: `asc apps info view --app APP_ID --locale en-US` (look at whatsNew field)
   - Google Play: Check recent history entries for previous release notes
3. Read any existing history entries for this app's release note patterns.

### Generate for Each Locale

For each locale in `config/app.yaml`:

1. Write the "What's New" text in the locale's language.
2. Follow these rules:
   - **App Store**: Max 4000 chars. Typically 3-8 bullet points. Use emoji sparingly if the app's tone supports it.
   - **Google Play**: Max 500 chars for release notes. More concise than App Store.
3. Lead with the most impactful feature.
4. Include version number if the app's convention includes it.
5. End with a positive note (e.g., "Enjoy!" or locale-appropriate equivalent).

### Review with User

Present all generated texts organized by locale. Ask the user to review and approve or request changes before pushing.

---

## Phase 3: Update Promotional Text (Optional)

If the user opted to update promotional text:

1. Read current promotional text for each locale:
   - App Store: `asc apps info view --app APP_ID --locale LOCALE`
2. Generate updated promotional text that highlights the new features:
   - **App Store**: Max 170 chars. Not indexed for search, but shown at top of listing.
3. Present for user review.

Note: Google Play does not have a separate promotional text field. The short description serves this purpose but is indexed for search, so changes should be considered carefully as part of keyword strategy.

---

## Phase 4: Push to Stores

### Backup First

For each locale being updated, save current metadata to `data/backup/YYYY-MM-DD/`:

- App Store: `LOCALE_metadata_before.json`
- Google Play: `gplay_LOCALE_before.json`

### Push to App Store (ASC CLI)

For each locale:

```bash
asc apps info edit --app APP_ID --locale LOCALE \
  --whats-new "What's New text here"
```

If promotional text was updated:
```bash
asc apps info edit --app APP_ID --locale LOCALE \
  --promotional-text "Promotional text here"
```

Note: "What's New" and promotional text can be updated without a new binary submission.

### Push to Google Play (gplay CLI)

1. Create an edit session:
   ```bash
   <gplay_path> edits create --package PACKAGE_NAME
   ```

2. For each locale, prepare a JSON file with the release notes and update the listing if needed.

3. Note: Google Play release notes are tied to tracks (production, beta, etc.), not listings. The approach depends on how the app manages releases. If the user is pushing a release through the Play Console UI, the release notes may need to be entered there instead.

4. Commit the edit:
   ```bash
   <gplay_path> edits commit --package PACKAGE_NAME --edit EDIT_ID
   ```

---

## Phase 5: Keyword Update (Optional)

If the user opted to update keywords based on new features:

1. For each new feature, brainstorm keyword opportunities:
   - Use `get_keyword_suggestions` from Astro for each feature term
   - Check popularity and difficulty scores
   - Score using the standard formula from CLAUDE.md

2. If strong candidates are found:
   - For App Store: Update the keyword field via ASC CLI
   - For Google Play: Suggest embedding new keywords into the full description

3. Add any new keywords to Astro tracking:
   ```
   add_keywords with the new keyword list
   ```

4. Present the keyword changes for user approval before pushing.

---

## Phase 6: Log to History

Save a history entry to `history/YYYY-MM-DD_whats-new.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "whats-new",
  "tools_used": ["asc", "gplay", "astro"],
  "app_config": "config/app.yaml",
  "summary": "Updated What's New for version X.X.X across N locales.",
  "version": "X.X.X",
  "features": [
    "Feature 1 description",
    "Feature 2 description"
  ],
  "changes": {
    "app_store": {
      "whats_new_updated": ["en-US", "de-DE", "..."],
      "promotional_text_updated": [],
      "keywords_updated": []
    },
    "google_play": {
      "release_notes_updated": ["en-US", "de-DE", "..."]
    },
    "astro": {
      "keywords_added": {}
    }
  },
  "metrics_snapshot": {},
  "recommendations_for_next": [
    "Monitor keyword rankings in 5-7 days if keywords were changed",
    "Check if promotional text change impacts conversion rate"
  ]
}
```

---

## Completion

Report to the user:
- Which locales were updated
- Which stores received the changes
- Whether keywords were modified
- Remind them to check the store listings in 15-30 minutes to verify changes are live
- Recommend a weekly check in 5-7 days to measure impact
