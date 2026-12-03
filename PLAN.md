# Project Plan: Urdu/Sindhi News-Digest Pipeline & Android Reader App

## 1. Directory Tree

```text
NEWS-READER-APP/
├── .env.example
├── .gitignore
├── PLAN.md
├── README.md
├── .github/
│   └── workflows/
│       └── update_feed.yml
├── data/
│   ├── articles.json
│   └── processed_files.json
├── pipeline/
│   ├── __init__.py
│   ├── config.py
│   ├── fetch_drive.py
│   ├── process_pdfs.py
│   ├── publish.py
│   ├── run.py
│   ├── schemas.py
│   ├── sources.yaml
│   ├── requirements.txt
│   └── tests/
│       ├── __init__.py
│       ├── fixtures/
│       │   └── sample_articles.json
│       ├── test_fetch_drive.py
│       ├── test_process_pdfs.py
│       ├── test_publish.py
│       └── test_schemas.py
└── mobile_app/
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── assets/
    │   └── fonts/
    │       └── .gitkeep
    ├── android/
    │   ├── build.gradle.kts
    │   ├── settings.gradle.kts
    │   ├── gradle.properties
    │   └── app/
    │       ├── build.gradle.kts
    │       └── src/main/
    │           ├── AndroidManifest.xml
    │           └── kotlin/com/newsdigest/reader/MainActivity.kt
    ├── lib/
    │   ├── main.dart
    │   ├── config.dart
    │   ├── l10n/
    │   │   └── app_strings.dart
    │   ├── models/
    │   │   └── article.dart
    │   ├── providers/
    │   │   └── app_state.dart
    │   ├── services/
    │   │   ├── feed_service.dart
    │   │   └── storage_service.dart
    │   ├── screens/
    │   │   ├── home_screen.dart
    │   │   ├── feed_screen.dart
    │   │   ├── bookmarks_screen.dart
    │   │   ├── reader_screen.dart
    │   │   └── about_screen.dart
    │   └── widgets/
    │       └── article_card.dart
    └── test/
        ├── widget_test.dart
        └── font_overflow_test.dart
```

## 2. JSON Schema & Field Rules

### `data/articles.json`
```json
{
  "last_updated": "2026-12-03T06:00:00Z",
  "articles": [
    {
      "id": "a1b2c3d4e5f6",
      "date": "2026-12-03",
      "source_name": "Daily Dawn",
      "source_url": "https://www.dawn.com",
      "category": "National",
      "title_ur": "Urdu headline (<= 80 chars)",
      "summary_ur": "First sentence. Second sentence.",
      "body_ur": "3 to 5 short paragraphs, max ~250 words.",
      "title_sd": "Sindhi headline (<= 80 chars)",
      "summary_sd": "First sentence. Second sentence.",
      "body_sd": "3 to 5 short paragraphs, max ~250 words."
    }
  ]
}
```
- `id`: First 12 hex chars of `sha256(source_name + date + english_working_title)`.
- `date`: `YYYY-MM-DD` (printed publication date in PDF, else file `modifiedTime`).
- `category`: Exactly one of `National | Economy | World | Science | Editorial`.
- `title_ur`, `title_sd`: `<= 80` characters.
- `summary_ur`, `summary_sd`: Exactly 2 sentences.
- `body_ur`, `body_sd`: 3 to 5 short paragraphs, max ~250 words; original summary/analysis with no verbatim copying and no quote > 1 sentence.
- `source_url`: `sources.yaml` `homepage_url` unless PDF prints a specific article URL.

### `data/processed_files.json`
```json
{
  "<drive_file_id>": {
    "name": "dawn_20261203.pdf",
    "modifiedTime": "2026-12-03T05:00:00.000Z",
    "processed_at": "2026-12-03T06:00:00Z"
  }
}
```

## 3. Pipeline Flow (`Drive -> Gemini -> Merge -> Commit`)

1. **Load config & state**: Read `GOOGLE_DRIVE_FOLDER_ID`, `GEMINI_API_KEY`, `GEMINI_MODEL` (default `gemini-2.5-flash`), `GOOGLE_SERVICE_ACCOUNT_JSON` / `GOOGLE_API_KEY`, `pipeline/sources.yaml`, and `data/processed_files.json`.
2. **Fetch Drive (`fetch_drive.py`)**:
   - Auth via `GOOGLE_SERVICE_ACCOUNT_JSON` (Service Account) or fallback `GOOGLE_API_KEY`.
   - List `mimeType='application/pdf'` in `GOOGLE_DRIVE_FOLDER_ID` with pagination.
   - Skip any `file_id` already in `data/processed_files.json`.
   - Match filename prefix against `pipeline/sources.yaml`. Unmatched files are skipped and logged (not marked processed).
   - Download matched PDFs to temp directory.
3. **Process PDFs (`process_pdfs.py`)**:
   - Check PDF size (> 50 MB) or page count (> 1,000 pages) using `pypdf`. Split into chunks if exceeded.
   - Upload PDF/chunks via `google-genai` Files API.
   - Request structured JSON (`response_mime_type="application/json"`, `response_schema=DigestResponse` Pydantic model).
   - Generate 5–8 bilingual stories (Urdu everyday vocabulary; Sindhi Arabic script with ٻ ڄ ڃ ڇ ڊ ڏ ڙ ڪ ڳ ڱ ڻ ڦ).
   - Validate with Pydantic; retry once on failure, else log and skip without marking processed.
   - Compute deterministic 12-char `id` and resolve `source_url` / `date`.
4. **Merge & Publish (`publish.py`)**:
   - Load existing `data/articles.json`, prepend new articles, dedupe by `id`, keep newest 200, set `last_updated` (UTC ISO-8601).
   - Write `data/articles.json` and `data/processed_files.json` atomically (temp file + `os.replace`) with `ensure_ascii=False, indent=2`.

## 4. GitHub Actions Design (`.github/workflows/update_feed.yml`)

- **Triggers**: `schedule` (`0 */6 * * *`) and `workflow_dispatch`.
- **Permissions**: `contents: write`.
- **Concurrency**: `group: update-feed`, `cancel-in-progress: false`.
- **Steps**:
  1. `actions/checkout@v4`
  2. `actions/setup-python@v5` (`python-version: '3.11'`, `cache: 'pip'`)
  3. `pip install -r pipeline/requirements.txt`
  4. `python -m pipeline.run` with env vars from `secrets` (`GEMINI_API_KEY`, `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_API_KEY`) and `vars` (`GOOGLE_DRIVE_FOLDER_ID`, `GEMINI_MODEL`).
  5. Check `git status --porcelain data/articles.json data/processed_files.json`; if changed, commit with `chore(feed): update <UTC timestamp> [skip ci]` and push using `GITHUB_TOKEN`.

## 5. Flutter Architecture (`/mobile_app`)

- **Packages**: `http`, `hive_ce`, `hive_ce_flutter`, `shared_preferences`, `share_plus`, `url_launcher`, `provider`.
- **State (`AppState extends ChangeNotifier`)**:
  - Holds `articles`, `bookmarkedIds`, `language` (`'ur'` | `'sd'`), `fontSize` (`16` | `19` | `22`), `isOffline`, `isLoading`.
  - Persists `language` and `fontSize` in `SharedPreferences`.
- **Storage (`StorageService`)**:
  - Uses `hive_ce_flutter` boxes: `articles_box` (JSON cache) and `bookmarks_box` (bookmarked article JSONs).
- **Fonts & RTL**:
  - Wrapped in `Directionality(textDirection: TextDirection.rtl)`.
  - `JameelNoori` (`assets/fonts/JameelNooriNastaleeq-Regular.ttf`, `height: 2.2`) for Urdu.
  - `MBBhittai` (`assets/fonts/MBBhittai-Regular.ttf`, `height: 1.8`) for Sindhi.
- **Screens**:
  - `HomeScreen`: AppBar with `اردو / سنڌي` toggle, BottomNavigationBar (Feed, Bookmarks, About).
  - `FeedScreen`: Pull-to-refresh, offline banner when network fails, list of `ArticleCard`s.
  - `BookmarksScreen`: Saved articles list.
  - `ReaderScreen`: Full title, body, font size selector (16/19/22), share button, bookmark toggle, "Open original" button (`url_launcher` external mode).
  - `AboutScreen`: Editorial policy, AI-generated notice, correction contact, sources list with homepage/email/postal placeholder, privacy policy link.

## 6. Verification Plan

1. **Pipeline tests**: `cd pipeline && pytest -q`
   - Validates Pydantic schema (valid data, bad category, missing field).
   - Validates `publish.py` merge (keeps 200, dedupes by `id`, newest first).
   - Validates `fetch_drive.py` processed-file skip & unlisted-source skip.
   - Uses `tests/fixtures/sample_articles.json` and mocked Gemini/Drive clients (no network).
2. **Flutter static analysis**: `cd mobile_app && flutter pub get && flutter analyze` (0 errors, 0 warnings).
3. **Flutter widget tests**: `cd mobile_app && flutter test`
   - Verifies feed renders from cached fixture in RTL.
   - Verifies font files exist (fails loudly with URLs if missing) and Urdu/Sindhi cards at Large size (22) render without text overflow.
4. **Android bundle**: `cd mobile_app && flutter build appbundle --debug` (or report if Android SDK / Flutter is unavailable).
