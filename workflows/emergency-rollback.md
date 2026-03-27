# Emergency Rollback Workflow

Restore previously backed-up metadata to App Store and/or Google Play when a change causes problems (ranking drops, broken text, wrong locale content, etc.).

---

## Phase 1: List Available Backups

1. Scan `data/backup/` for available backup directories:
   ```
   data/backup/
     2026-03-20/
       en-US_metadata_before.json
       de-DE_metadata_before.json
       gplay_en-US_before.json
       gplay_de-DE_before.json
     2026-03-15/
       en-US_metadata_before.json
       ...
   ```

2. Present the backups in a table:

   | Date | Locales (App Store) | Locales (Google Play) | Related Action |
   |------|--------------------|-----------------------|----------------|

3. For the "Related Action" column, check `history/` for entries on the same date to provide context about what change was made.

If no backups are found, inform the user that no rollback is possible. Recommend manually checking the current store metadata and recreating it.

---

## Phase 2: User Selects Rollback Target

Ask the user:

1. **Which backup date** to restore from.
2. **Which locale(s)** to roll back (or "all" for every locale in that backup).
3. **Which store(s)**: App Store, Google Play, or both.
4. **Confirm the rollback**: Show the user what will be restored (field values from the backup) and what the current values are. Ask for explicit confirmation before proceeding.

---

## Phase 3: Read Backup Files

For each selected locale and store:

### App Store Backup Format (`LOCALE_metadata_before.json`)

Expected fields:
```json
{
  "locale": "en-US",
  "title": "...",
  "subtitle": "...",
  "keywords": "...",
  "description": "...",
  "promotionalText": "...",
  "whatsNew": "..."
}
```

### Google Play Backup Format (`gplay_LOCALE_before.json`)

Expected fields:
```json
{
  "locale": "en-US",
  "title": "...",
  "shortDescription": "...",
  "fullDescription": "..."
}
```

Read each file and validate the content is not empty or malformed. If a backup file is corrupted or incomplete, warn the user and skip that locale.

---

## Phase 4: Backup Current State Before Rollback

Before overwriting anything, save the current (problematic) state as its own backup. This allows rolling forward if the rollback itself causes issues.

Save to `data/backup/YYYY-MM-DD-rollback-pre/`:
- App Store: `asc apps info view --app APP_ID --locale LOCALE` for each locale
- Google Play: Read current listings via gplay CLI

---

## Phase 5: Push Rollback to App Store

Requires: **ASC CLI**

For each selected App Store locale:

1. Restore keywords and promotional text (no version needed):
   ```bash
   asc apps info edit --app APP_ID --locale LOCALE \
     --keywords "backed_up_keywords" \
     --promotional-text "backed_up_promotional_text"
   ```

2. Restore "What's New" (no version needed):
   ```bash
   asc apps info edit --app APP_ID --locale LOCALE \
     --whats-new "backed_up_whats_new"
   ```

3. Note: Title and subtitle cannot be rolled back without a pending version. If the backup contains different title/subtitle values, warn the user:
   - Title changes require a new version submission.
   - Subtitle changes require a pending version (app must not be READY_FOR_SALE).

4. Verify each locale after restoration:
   ```bash
   asc apps info view --app APP_ID --locale LOCALE
   ```

---

## Phase 6: Push Rollback to Google Play

Requires: **gplay CLI**

1. Create an edit session:
   ```bash
   <gplay_path> edits create --package PACKAGE_NAME
   ```

2. For each selected Google Play locale, prepare the backup JSON and update:
   ```bash
   <gplay_path> listings update --package PACKAGE_NAME \
     --edit EDIT_ID --locale GPLAY_LOCALE --json @/path/to/backup.json
   ```

3. Validate the edit:
   ```bash
   <gplay_path> edits validate --package PACKAGE_NAME --edit EDIT_ID
   ```

4. Commit:
   ```bash
   <gplay_path> edits commit --package PACKAGE_NAME --edit EDIT_ID
   ```

5. Verify by reading back each locale:
   ```bash
   <gplay_path> edits create --package PACKAGE_NAME
   <gplay_path> listings get --package PACKAGE_NAME --edit NEW_EDIT_ID --locale GPLAY_LOCALE
   ```

---

## Phase 7: Log Rollback to History

Save a history entry to `history/YYYY-MM-DD_rollback.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "rollback",
  "tools_used": ["asc", "gplay"],
  "app_config": "config/app.yaml",
  "summary": "Rolled back metadata for [locales] to backup from [backup_date].",
  "rollback_details": {
    "backup_date": "YYYY-MM-DD",
    "reason": "User-provided reason",
    "locales_rolled_back": ["en-US", "de-DE"],
    "stores": ["app_store", "google_play"],
    "pre_rollback_backup": "data/backup/YYYY-MM-DD-rollback-pre/"
  },
  "changes": {
    "app_store": {
      "keywords_restored": ["en-US", "de-DE"],
      "promotional_text_restored": ["en-US"],
      "whats_new_restored": ["en-US"],
      "title_subtitle_skipped": true
    },
    "google_play": {
      "listings_restored": ["en-US", "de-DE"]
    },
    "astro": {}
  },
  "metrics_snapshot": {},
  "recommendations_for_next": [
    "Monitor rankings over the next 3-5 days to confirm recovery",
    "Pre-rollback state saved at data/backup/YYYY-MM-DD-rollback-pre/ if needed",
    "Investigate root cause of the issue before making further changes"
  ]
}
```

---

## Completion

Report to the user:
- Which locales were restored and on which stores
- Any fields that could NOT be rolled back (title, subtitle) and why
- Location of the pre-rollback backup in case they need to reverse the rollback
- Recommend monitoring rankings for 3-5 days to confirm recovery
