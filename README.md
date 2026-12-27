# MeetingAI

**An intelligent meeting assistant for your phone.** Import a recording or a transcript and get back the transcript, a summary, the decisions, the tasks with the people responsible, and a meeting report (compte rendu) you can share as a PDF.

The project has two parts that talk to each other over HTTP:

- **Backend** (this folder): a FastAPI service that runs speech-to-text with Whisper and the analysis with an LLM.
- **Mobile app** (`mobile/`): a Flutter app called **Rembo**, named after its tape-recorder mascot.

Developed by **Seifeddine Hamdi**, **Aziza Bellanes** and **Mohamed Yassin Ghaoui**.

## Demo
 (also on [Google Drive](https://drive.google.com/file/d/1hl_CwiMIUNzH8zvV1sWE2gxfM07YspxF/view?usp=sharing))

https://github.com/user-attachments/assets/57583ffc-7b2b-41c7-9db4-8acac33c5c6b





## Screenshots

| Meeting summary | Tasks | Report |
|---|---|---|
| <img src="docs/screenshots/meeting-summary.png" width="240"> | <img src="docs/screenshots/tasks.png" width="240"> | <img src="docs/screenshots/report.png" width="240"> |

*Shown with the app's built-in sample meetings.*

## Features

- **Import** an audio or video file, a transcript file (`.txt`, `.md`, `.srt`, `.vtt`) or text pasted into the app.
- **Speech-to-text** with Whisper. The spoken language is detected automatically, and long recordings are cut into 15-minute pieces.
- **Summary, key points, decisions and tasks** produced by an LLM as one validated JSON document.
- **Tasks with owners.** Each task has the person responsible (or an explicit "no owner"), a due date and a checkbox. The Tasks screen can be filtered by person.
- **Evidence and timing.** Every decision and task carries the exact quote it came from and its time in the recording, shown on a meeting timeline. Tapping one jumps the player to that moment.
- **Participants and open questions** found in the meeting.
- **Translation** of the summary, decisions, tasks and transcript into Arabic, English, French, Spanish, German or Italian.
- **Meeting report (compte rendu)** previewed in the app and shared as a PDF, in the chosen language. Arabic is laid out right to left.
- **Offline storage.** Meetings are kept in a local SQLite database on the phone.
- **Demo mode.** Without a server the app works with sample meetings.
- **Choice of AI provider.** Any OpenAI-compatible endpoint works (Groq, OpenRouter, Gemini, Ollama), set in `.env`.

## How it works

```mermaid
flowchart LR
    A["Flutter app (Rembo)"] -- "POST /meetings: audio or text" --> B["FastAPI backend"]
    B --> C["ffmpeg: mono 16 kHz, 15-min pieces"]
    C --> D["Whisper: transcript with times"]
    D --> E["LLM: summary, decisions, tasks"]
    E --> F["Minutes and optional translation"]
    A -- "GET /meetings/id: poll status" --> B
    F --> A
```

1. The app uploads the file (or the pasted text) and receives a job id immediately.
2. The backend works in the background and reports its `stage` (`converting`, `transcribing`, `analyzing`, `translating`) and a `progress` value from 0 to 1.
3. The app polls the job, then stores the finished result in its local database.

Jobs are kept in the backend's memory, so the app is the permanent store of the meetings.

## Repository layout

```
app/            Backend: routes (main.py), job pipeline, schemas, services
  services/       audio, transcription, analysis, translation, minutes, languages, text
tests/          Backend tests (pytest)
mobile/         Flutter app (Rembo)
  lib/            Screens, widgets, data layer (Drift database, server client), PDF report
  test/           App tests
docs/           Backend reference, screenshots, demo video
.github/        Workflow that builds the Android APK
.env.example    Backend settings to copy to .env
```

## Getting started

### 1. Backend

Requirements: Python 3.12 or newer, [ffmpeg](https://ffmpeg.org/) on the PATH, and an API key for a Whisper and LLM provider (the defaults use [Groq](https://console.groq.com/), which has a free tier).

```bash
python -m venv .venv
source .venv/bin/activate          # Windows (cmd): .venv\Scripts\activate
python -m pip install -r requirements.txt
cp .env.example .env               # Windows (cmd): copy .env.example .env
```

Open `.env` and fill in your keys. The file stays on your machine: `.env` is in `.gitignore`.

```ini
STT_BASE_URL=https://api.groq.com/openai/v1
STT_API_KEY=your-key-here
STT_MODEL=whisper-large-v3-turbo

LLM_BASE_URL=https://api.groq.com/openai/v1
LLM_API_KEY=your-key-here
LLM_MODEL=openai/gpt-oss-120b

# API_KEY=             # optional: require an X-API-Key header (see "Known limits")
MAX_UPLOAD_MB=200
```

Start the server and check that it is up:

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Open <http://localhost:8000/health>: it answers `{"status":"ok", ...}`. Interactive API docs are at <http://localhost:8000/docs>, where you can also try an upload without the app.

`--host 0.0.0.0` lets a phone on the same Wi-Fi reach the server. Windows may ask you to allow Python through the firewall.

More detail, including the conda setup, is in [docs/backend.md](docs/backend.md).

### 2. Mobile app

Requirements: [Flutter](https://docs.flutter.dev/get-started/install) (stable channel) and an Android phone or emulator.

```bash
cd mobile
flutter pub get
flutter run
```

On the first screen, tap **Or try with sample meetings** to explore without a server.

**Connect the app to the backend.** Tap **+**, then **Connect**, and enter the server address:

| Where the app runs | Address |
|---|---|
| Android emulator | `http://10.0.2.2:8000` |
| Phone on the same Wi-Fi | `http://<your-computer-ip>:8000` (for example `http://192.168.1.20:8000`) |

Plain `http://` addresses are allowed in the Android build. Leave the field empty to go back to demo mode.

### 3. Install the app on a phone without Flutter (APK)

The workflow in `.github/workflows/android-apk.yml` builds the APK on GitHub.

**Download it:** open the repository's **Releases** page and take `rembo.apk` from the release called **Latest Android APK**. Every build on `main` replaces it, so it always matches the newest code.

1. On the phone, open the Releases page, download `rembo.apk` and open it. Android asks once to allow installing apps from this source.
2. To build it yourself, open the **Actions** tab, choose **Android APK** and click **Run workflow**. It also runs by itself whenever `mobile/` changes on `main`. A finished run keeps the file as the `rembo-apk` artifact at the bottom of the run page (a zip containing `app-release.apk`).

Only builds on `main` update the Release; builds on other branches stay in Actions.

The APK is signed with a fixed **test** key, `mobile/android/app/rembo-test.jks`, committed on purpose. Because every build uses the same key, a new APK installs over the previous one and keeps the saved meetings. It is meant for testing, not for publishing on the Play Store, where you would create your own private key.

## API

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/health` | Server status and the models in use |
| `GET` | `/languages` | Translation languages: `[{"code": "fr", "name": "Français"}, ...]` |
| `POST` | `/meetings` | Start a job (returns `202` and the job) |
| `GET` | `/meetings/{id}` | Job status and, when done, the result |

`POST /meetings` takes a multipart form. Send **either** `file` or `transcript`:

| Field | Meaning |
|---|---|
| `file` | Audio or video file, or a `.txt`, `.md`, `.srt`, `.vtt` transcript |
| `transcript` | Transcript as text, instead of a file |
| `title` | Optional title hint |
| `language` | Optional ISO 639-1 hint for Whisper (for example `fr`); detected automatically if omitted |
| `target_language` | Optional translation target: `ar`, `en`, `fr`, `es`, `de`, `it` |

Example:

```bash
curl -F "file=@meeting.mp3" -F "target_language=fr" http://localhost:8000/meetings
# {"id":"3f2a...","status":"queued", ...}
curl http://localhost:8000/meetings/3f2a...
```

A job looks like this while it runs and when it ends:

```json
{ "id": "3f2a...", "status": "processing", "stage": "transcribing", "progress": 0.1 }
{ "id": "3f2a...", "status": "done", "progress": 1.0, "result": { "...": "..." } }
{ "id": "3f2a...", "status": "failed", "error": "...", "error_code": "empty_transcript" }
```

`status` is `queued`, `processing`, `done` or `failed`. `error_code` is a stable identifier (`invalid_audio`, `empty_transcript`, `invalid_llm_output`, `internal_error`) that the app turns into a message.

The `result` contains:

| Field | Content |
|---|---|
| `title`, `summary`, `key_points` | Title, summary and key points |
| `decisions` | Decisions as plain strings |
| `decision_details` | `[{text, quote, segment, start}]`: each decision with its supporting quote and time |
| `tasks` | `[{description, owner, due, quote, segment, start}]`; `owner` is `null` when nobody is named |
| `participants`, `open_questions` | People and unanswered questions |
| `transcript`, `segments` | Full text, and `[{start, end, text}]` line by line (times in seconds; `null` for text imports) |
| `duration` | Length in seconds (audio only) |
| `minutes_markdown` | The meeting report written as Markdown |
| `source_language`, `language` | Language spoken, and language of the result fields |
| `target_language`, `transcript_translated` | Present when a translation was requested |

## Tests

Backend (the AI providers are replaced by fakes, ffmpeg is real):

```bash
python -m pytest -q
```

App:

```bash
cd mobile
flutter test
```

`mobile/test_tool/server_e2e_test.dart` runs the app's data layer against the real backend code with a fake AI, from import to result.

## Technology

| Part | Technology |
|---|---|
| Backend | Python, FastAPI, Pydantic, ffmpeg, the OpenAI client library for any compatible provider |
| Speech-to-text | Whisper (`whisper-large-v3-turbo` on Groq by default) |
| Analysis | An LLM (`openai/gpt-oss-120b` on Groq by default) returning validated JSON |
| App | Flutter, Riverpod (state), go_router (navigation), Dio (network), Drift (SQLite), just_audio, pdf and printing |

## Known limits

- Jobs live in the backend's memory (the last 200 are kept) and are lost when it restarts. The app keeps the finished meetings.
- There are no user accounts. The optional `API_KEY` setting makes the backend require an `X-API-Key` header, but the app does not send one yet, so leave it empty when using the app, and keep the server on your own network.
- Free provider plans have rate limits and the model names change over time. If a call says "model not found", update `LLM_MODEL` or `STT_MODEL` in `.env`.
- Times on decisions and tasks, the timeline and tap-to-listen only exist for audio imports. Pasted text and transcript files have no timing.
- The app has been built and tested for Android. The `ios/` folder is the standard Flutter template and has not been tried.
