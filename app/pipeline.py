import logging
import shutil
import tempfile
from dataclasses import dataclass
from pathlib import Path

from openai import OpenAIError

from .errors import EmptyTranscriptError, PipelineError
from .jobs import Job
from .schemas import MeetingResult, Status
from .services.analysis import analyze_transcript
from .services.audio import prepare_audio
from .services.minutes import render_minutes
from .services.transcription import transcribe_files
from .services.translation import translate_text

log = logging.getLogger("meetingai")


@dataclass(frozen=True)
class JobRequest:
    workdir: Path
    audio_path: Path | None = None
    transcript: str | None = None
    language: str | None = None
    title: str | None = None
    target_language: str | None = None


def new_workdir() -> Path:
    return Path(tempfile.mkdtemp(prefix="meetingai_"))


def _fail(job: Job, code: str, message: str) -> None:
    job.error, job.error_code = message, code
    job.status = Status.failed


def run_job(job: Job, req: JobRequest) -> None:
    """Runs in a worker thread. Always cleans the temp folder, always ends in done/failed."""
    try:
        job.status = Status.processing
        transcript = req.transcript
        if req.audio_path is not None:
            job.stage = "converting"
            parts = prepare_audio(req.audio_path, req.workdir)
            job.stage = "transcribing"
            transcript = transcribe_files(parts, req.language)
        if not transcript or not transcript.strip():
            raise EmptyTranscriptError("The transcript is empty (no speech detected?)")

        job.stage = "analyzing"
        analysis = analyze_transcript(transcript, req.title, req.target_language)
        translated = None
        if req.target_language and analysis.source_language != req.target_language:
            job.stage = "translating"
            translated = translate_text(transcript, req.target_language)

        job.result = MeetingResult(
            **analysis.model_dump(),
            transcript=transcript,
            minutes_markdown=render_minutes(analysis),
            target_language=req.target_language,
            transcript_translated=translated,
        )
        job.stage = None
        job.status = Status.done
    except PipelineError as exc:
        log.warning("job %s failed: %s", job.id, exc)
        _fail(job, exc.code, str(exc))
    except OpenAIError as exc:
        log.warning("job %s provider error: %s", job.id, exc)
        _fail(job, "provider_error", str(exc))
    except Exception:
        log.exception("job %s crashed", job.id)
        _fail(job, "internal_error", "Unexpected server error")
    finally:
        shutil.rmtree(req.workdir, ignore_errors=True)
