import re
import secrets
import shutil
from pathlib import Path

from fastapi import BackgroundTasks, Depends, FastAPI, File, Form, Header, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

from . import jobs
from .config import settings
from .pipeline import JobRequest, new_workdir, run_job
from .schemas import JobView
from .services.languages import SUPPORTED
from .services.text import decode_text, subtitle_to_text

app = FastAPI(title="MeetingAI API", version="0.2.0")
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"https?://(?:localhost|127\.0\.0\.1)(?::\d+)?",
    allow_methods=["GET", "POST"],
)

TEXT_EXT = {".txt", ".md"}
SUBTITLE_EXT = {".srt", ".vtt"}
BLOCK = 1024 * 1024


def require_api_key(x_api_key: str | None = Header(None)) -> None:
    if settings.api_key and not secrets.compare_digest(x_api_key or "", settings.api_key):
        raise HTTPException(401, "Missing or invalid X-API-Key header")


async def save_upload(file: UploadFile, dest: Path) -> None:
    limit, size = settings.max_upload_mb * BLOCK, 0
    with dest.open("wb") as out:
        while block := await file.read(BLOCK):
            size += len(block)
            if size > limit:
                raise HTTPException(413, f"File larger than {settings.max_upload_mb} MB")
            out.write(block)


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "stt_model": settings.stt_model, "llm_model": settings.llm_model}


@app.get("/languages")
def languages() -> list[dict]:
    """Languages offered as translation targets (for the app's language picker)."""
    return [{"code": code, "name": native} for code, (_, native) in SUPPORTED.items()]


@app.post("/meetings", response_model=JobView, status_code=202, dependencies=[Depends(require_api_key)])
async def create_meeting(
    background: BackgroundTasks,
    file: UploadFile | None = File(None, description="audio/video file, or a .txt transcript"),
    transcript: str | None = Form(None, description="transcript text (alternative to a file)"),
    title: str | None = Form(None),
    language: str | None = Form(None, description="ISO 639-1 hint for Whisper, e.g. fr. Auto-detect if omitted"),
    target_language: str | None = Form(None, description="translate results into: ar, en, fr, es, de, it"),
) -> JobView:
    if file is None and not (transcript and transcript.strip()):
        raise HTTPException(422, "Send an audio file, a .txt file, or a 'transcript' text field")
    target = (target_language or "").strip().lower() or None
    if target and target not in SUPPORTED:
        raise HTTPException(422, f"Unsupported target_language '{target}'. Use one of: {', '.join(SUPPORTED)}")
    hint = (language or "").strip().lower()
    hint = hint if re.fullmatch(r"[a-z]{2,3}", hint) else None

    workdir = new_workdir()
    audio_path, text = None, transcript
    try:
        if file is not None:
            dest = workdir / f"upload{Path(file.filename or '').suffix.lower() or '.bin'}"
            await save_upload(file, dest)
            if dest.suffix in TEXT_EXT | SUBTITLE_EXT:
                text = decode_text(dest.read_bytes())
                if dest.suffix in SUBTITLE_EXT:
                    text = subtitle_to_text(text)
            else:
                audio_path = dest
    except Exception:
        shutil.rmtree(workdir, ignore_errors=True)
        raise

    job = jobs.create()
    background.add_task(run_job, job, JobRequest(workdir, audio_path, text, hint, title, target))
    return job.view()


@app.get("/meetings/{job_id}", response_model=JobView, dependencies=[Depends(require_api_key)])
def get_meeting(job_id: str) -> JobView:
    job = jobs.get(job_id)
    if job is None:
        raise HTTPException(404, "Unknown meeting id (the server may have restarted)")
    return job.view()
