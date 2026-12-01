# Hatl3ab (هتلعب)

Offline Arabic-first party trivia mobile game (Android & iOS).

## Backend (Supabase)

The backend lives in the `hatl3ab-BackEnd` repo, and production content comes from the client's Google Sheet. To run the app against Supabase, copy `env/example.json` to `env/dev.json`, fill it in, then:
```powershell
flutter run --dart-define-from-file=env/dev.json
```
The Supabase repos are ready but not wired to screens yet. See the Supabase section in `docs/ARCHITECTURE.md`. The Excel → `content.json` pipeline below feeds the offline build only.

## Content Pipeline (`tool/excel_to_json`)

Game questions live in `assets/content/content.json` with offline media files under `assets/content/media/`.
You can author questions in Excel (`.xlsx`) and convert them to `content.json` using the Python script in `tool/excel_to_json/`.

### 1. Install dependency
```bash
pip install -r tool/excel_to_json/requirements.txt
```

### 2. Required Excel columns (row 1)
| Column | Required | Notes |
|---|---|---|
| `section` | Yes | Section display name (e.g. `مصر والمصريين`) |
| `category` | Yes | Category display name (e.g. `تاريخ مصر`) |
| `category_image` | Yes (first row of category) | Relative path under `assets/content/` (e.g. `media/cat_egypt_history.png`) |
| `category_description` | Yes (first row of category) | Short description shown in the `(i)` sheet |
| `points` | Yes | `200`, `400`, or `600` |
| `question_text` | Yes | Question prompt text |
| `question_image` | No | Optional image path under `assets/content/` |
| `question_video` | No | Optional video path under `assets/content/` |
| `question_audio` | No | Optional audio path under `assets/content/` |
| `answer_text` | Yes | Short answer text |
| `answer_image` | No | Optional answer image path |
| `answer_video` | No | Optional answer video path |
| `answer_audio` | No | Optional answer audio path |

*(Optional columns `section_id`, `category_id`, `question_id` are also supported if you want explicit IDs.)*

### 3. Generate a starter Excel template
```bash
python tool/excel_to_json/excel_to_json.py --template questions_template.xlsx
```

### 4. Convert `.xlsx` to `assets/content/content.json`
```bash
python tool/excel_to_json/excel_to_json.py questions.xlsx -o assets/content/content.json --check-media assets/content
```
