from pathlib import Path

from ..config import settings
from .providers import stt_client


def transcribe_files(parts: list[Path], language: str | None = None) -> str:
    """Transcribe each segment in order and join the texts. Language is auto-detected when None."""
    texts = []
    for part in parts:
        with part.open("rb") as fh:
            kwargs = {"model": settings.stt_model, "file": (part.name, fh), "response_format": "text"}
            if language:
                kwargs["language"] = language
            out = stt_client().audio.transcriptions.create(**kwargs)
        texts.append((out if isinstance(out, str) else out.text).strip())
    return "\n\n".join(t for t in texts if t)
