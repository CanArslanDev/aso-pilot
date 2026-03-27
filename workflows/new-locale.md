# New Locale Addition Workflow

Add a new locale to both App Store and Google Play, including keyword research, metadata generation, and tracking setup.

---

## Phase 1: Locale Selection

Ask the user which locale to add. Confirm:

1. **Locale code**: Use App Store format as the canonical reference (e.g., `tr`, `ja`, `ko`, `zh-Hans`).
2. **Google Play equivalent**: Map automatically using the locale table in CLAUDE.md (e.g., `tr` -> `tr-TR`, `ja` -> `ja-JP`).
3. **Confirm the locale is not already active**:
   - App Store: `asc apps info view --app APP_ID --locale LOCALE` — if it returns data, the locale already exists.
   - Google Play: Check current listings via `<gplay_path> listings list --package PACKAGE --edit EDIT_ID`.

If the locale already exists on one platform but not the other, note which platform needs the addition.

---

## Phase 2: Keyword Research for the New Locale

Requires: **Astro MCP**

1. Load `config/app.yaml` to get feature keywords and competitors.

2. For each feature keyword, get suggestions in the target locale's language:
   - Call `get_keyword_suggestions` with the feature terms translated/adapted to the target language.
   - Call `extract_competitors_keywords` for competitors in the target locale's store.
   - Call `search_app_store` with relevant terms to see what competitors rank for.

3. Score all discovered keywords using the standard formula:
   ```
   SCORE = (popularity * 0.35) + ((100 - difficulty) * 0.25) + (competitor_presence * 0.20) + (relevance * 0.20)
   ```

4. Categorize:
   - **Priority A** (>=70): Must include in metadata
   - **Priority B** (50-69): Include if space permits
   - **Priority C** (30-49): Track but do not optimize for yet

5. Save keyword research to `data/research/LOCALE_keyword_opportunities_YYYY-MM-DD.json`.

6. Present the top keywords to the user for review.

---

## Phase 3: Generate Localized Metadata

Using the keyword research and the app's existing en-US metadata as a reference, generate:

### For App Store (ASC)

| Field | Max Length | Rules |
|-------|-----------|-------|
| Title | 30 chars | Must include top keyword. Keep brand name. |
| Subtitle | 30 chars | Second most important keyword phrase. |
| Keywords | 100 chars | Comma-separated, no spaces. Do NOT repeat title/subtitle words. |
| Description | 4000 chars | Conversion-focused. Not indexed for search. |
| Promotional Text | 170 chars | Highlight key value proposition. |

### For Google Play (gplay)

| Field | Max Length | Rules |
|-------|-----------|-------|
| Title | 30 chars | Must include top keyword. Keep brand name. |
| Short Description | 80 chars | Keyword-rich AND compelling. Indexed for search. |
| Full Description | 4000 chars | Naturally embed keywords. Indexed and heavily weighted. |

### Generation Guidelines

- Write in the target locale's native language. Do NOT just translate from English — adapt for the local market.
- Use natural, fluent language. Keyword stuffing hurts conversion.
- For App Store keywords field: use singular forms only (Apple matches plurals automatically).
- For Google Play full description: repeat high-priority keywords 2-3 times naturally across the text.
- Respect character limits strictly. Count characters before presenting.

Present all generated metadata to the user for review and approval.

---

## Phase 4: Create Locale in App Store

Requires: **ASC CLI**

1. Backup: Save any existing locale data (if partially configured) to `data/backup/YYYY-MM-DD/`.

2. Determine how to create the locale:
   - Keywords and promotional text can be set without a pending version.
   - Description and "What's New" require a version-level locale creation.
   - Subtitle changes require a pending version (app must NOT be in READY_FOR_SALE state).

3. Update app-level fields (keywords, promotional text):
   ```bash
   asc apps info edit --app APP_ID --locale LOCALE \
     --keywords "keyword1,keyword2,keyword3" \
     --promotional-text "Promotional text here"
   ```

4. If a pending version exists, create the version-level locale:
   ```bash
   asc localizations create --version VERSION_ID --locale LOCALE \
     --keywords "keyword1,keyword2,keyword3" \
     --description "Full description here" \
     --whats-new "What's new text here"
   ```

5. If subtitle needs to be set and a pending version exists:
   ```bash
   asc localizations update --app APP_ID --type app-info --locale LOCALE \
     --subtitle "Subtitle text"
   ```

6. Verify: `asc apps info view --app APP_ID --locale LOCALE` to confirm all fields are set.

---

## Phase 5: Create Locale in Google Play

Requires: **gplay CLI**

1. Create an edit session:
   ```bash
   <gplay_path> edits create --package PACKAGE_NAME
   ```
   Save the edit ID.

2. Prepare the listing JSON file at a temporary path:
   ```json
   {
     "title": "Localized Title (max 30 chars)",
     "shortDescription": "Keyword-rich short description (max 80 chars)",
     "fullDescription": "Full description with naturally embedded keywords (max 4000 chars)"
   }
   ```

3. Create/update the listing:
   ```bash
   <gplay_path> listings update --package PACKAGE_NAME \
     --edit EDIT_ID --locale GPLAY_LOCALE --json @/path/to/listing.json
   ```

4. Validate:
   ```bash
   <gplay_path> edits validate --package PACKAGE_NAME --edit EDIT_ID
   ```

5. Commit:
   ```bash
   <gplay_path> edits commit --package PACKAGE_NAME --edit EDIT_ID
   ```

6. Verify: Read back the listing to confirm it was saved correctly:
   ```bash
   <gplay_path> edits create --package PACKAGE_NAME
   <gplay_path> listings get --package PACKAGE_NAME --edit NEW_EDIT_ID --locale GPLAY_LOCALE
   ```

---

## Phase 6: Add Keywords to Astro Tracking

Requires: **Astro MCP**

1. Compile the final keyword list from the metadata that was pushed:
   - All words from title, subtitle, and keyword field (App Store)
   - Key phrases from title and short description (Google Play)
   - Priority A and B keywords from the research

2. Add keywords to tracking for the new locale's store:
   ```
   add_keywords with the keyword list for the target store/country
   ```

3. Tag the new keywords:
   ```
   manage_tag: create tag "locale-LOCALE-YYYY-MM-DD"
   set_keyword_tag: assign the tag to all new keywords
   ```

4. Report how many keywords were added to tracking.

---

## Phase 7: Log to History

Save a history entry to `history/YYYY-MM-DD_new-locale.json`:

```json
{
  "date": "YYYY-MM-DD",
  "action": "new-locale",
  "tools_used": ["astro", "asc", "gplay"],
  "app_config": "config/app.yaml",
  "locale_added": "LOCALE",
  "summary": "Added LOCALE locale to both App Store and Google Play. X keywords tracked.",
  "changes": {
    "app_store": {
      "new_locales": ["LOCALE"],
      "fields_set": ["title", "subtitle", "keywords", "description", "promotional_text"]
    },
    "google_play": {
      "new_locales": ["GPLAY_LOCALE"],
      "fields_set": ["title", "shortDescription", "fullDescription"]
    },
    "astro": {
      "keywords_added": {"STORE_CODE": 0},
      "tags_created": ["locale-LOCALE-YYYY-MM-DD"]
    }
  },
  "metrics_snapshot": {
    "keywords_tracked": 0,
    "keywords_ranked": 0
  },
  "recommendations_for_next": [
    "Check rankings in 7-10 days — new locales take time to index",
    "Monitor conversion rate for the new locale",
    "Consider adding locale-specific screenshots and preview videos"
  ]
}
```

Update `config/app.yaml` to add the new locale to the `locales` list if it is not already there.

---

## Completion

Report to the user:
- Locale successfully added to both stores (or note which store was skipped)
- Number of keywords now being tracked for this locale
- Top priority keywords and their current state
- Remind that new locales take 7-10 days to fully index in search
- Recommend a weekly check to monitor initial ranking performance
