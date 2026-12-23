# Backend reference (FastAPI)

Detailed notes about the backend in the repository root. The project overview is in the [main README](../README.md).

Audio, a transcript file (.txt, .md, .srt, .vtt) or pasted text in -> transcript, summary, decisions, tasks with owners, minutes, optional translation.

## Pipeline
`ffmpeg` (mono 16 kHz, 15-min segments) -> Whisper (speech-to-text, language auto-detected) -> LLM (one validated JSON:
summary, key points, decisions, tasks) -> minutes rendered by code -> optional translation of the transcript.
Providers are plain OpenAI-compatible endpoints configured in `.env` (Groq, OpenRouter, Gemini, Ollama...).

## Run (conda variant)
Requirements: Python 3.12+, **ffmpeg** on the PATH, a Groq (or compatible) API key.
```powershell
conda create -n meetingai python=3.12 -y    
conda activate meetingai
conda install -c conda-forge ffmpeg -y
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
Open http://localhost:8000/docs. Next sessions: `conda activate meetingai`, then the `uvicorn` line.

## Test
`python -m pytest -q` (AI providers are faked, ffmpeg is real).

## Layout
```
app/main.py        routes, upload handling, API key
app/pipeline.py    job orchestration (JobRequest -> result / error code)
app/schemas.py     API models
app/errors.py      error codes
app/services/      audio, transcription, analysis, translation, minutes, languages
tests/             pytest
```

## Result fields
Besides `transcript` (one string), `decisions` (strings) and `tasks[].description/owner/due`, the result also has:
- `segments`: `[{start, end, text}]`, the transcript line by line (times in seconds when it came from audio, `null` for text imports)
- `decision_details`: `[{text, quote, segment, start}]`; `tasks[]` also carry `quote`, `segment`, `start`. `quote` is copied from the transcript, `segment` is its index in `segments`, `start` its time
- `participants`, `open_questions`, `duration`
- on the job itself: `progress` (0..1) next to `stage`

## Known limits
- Jobs live in memory (last 200 kept): the app must store results itself.
- No user accounts. Set `API_KEY` before exposing the server beyond your own network.
- Free-tier models and quotas change often; if a call says "model not found", update `LLM_MODEL` / `STT_MODEL`.
