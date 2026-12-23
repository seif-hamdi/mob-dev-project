from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

from openai import BadRequestError

from ..config import settings
from ..schemas import Segment
from .providers import stt_client


@dataclass
class Transcription:
    text: str  # whole transcript, parts separated by a blank line
    segments: list[Segment] = field(default_factory=list)  # with start/end in seconds from the file start
    duration: float | None = None


def _ask_whisper(fh, name: str, language: str | None):
    kwargs = {"model": settings.stt_model, "file": (name, fh)}
    if language:
        kwargs["language"] = language
    try:
        return stt_client().audio.transcriptions.create(
            **kwargs, response_format="verbose_json", timestamp_granularities=["segment"]
        )
    except BadRequestError:
        # A provider without verbose_json: plain text only, the app then shows no times.
        fh.seek(0)
        return stt_client().audio.transcriptions.create(**kwargs, response_format="text")


def transcribe_files(
    parts: list[Path],
    language: str | None = None,
    on_part: Callable[[int, int], None] | None = None,
) -> Transcription:
    """Transcribe each audio part in order. Times of later parts are shifted by the length of the earlier ones.

    Language is auto-detected when None. `on_part(done, total)` reports progress.
    """
    texts: list[str] = []
    segments: list[Segment] = []
    offset, timed = 0.0, True  # timed: every part came back with times
    for i, part in enumerate(parts):
        with part.open("rb") as fh:
            out = _ask_whisper(fh, part.name, language)
        if isinstance(out, str):
            text, raw_segments, length = out.strip(), [], None
        else:
            text = (out.text or "").strip()
            raw_segments = getattr(out, "segments", None) or []
            length = getattr(out, "duration", None)
        if text:
            texts.append(text)
        if raw_segments:
            for seg in raw_segments:
                get = seg.get if isinstance(seg, dict) else lambda k, d=None, s=seg: getattr(s, k, d)
                line = (get("text") or "").strip()
                if line:
                    segments.append(Segment(start=offset + float(get("start", 0)), end=offset + float(get("end", 0)), text=line))
        elif text:
            timed = False
            segments.append(Segment(text=text))
        offset += float(length) if length else float(settings.segment_seconds)
        if on_part:
            on_part(i + 1, len(parts))
    return Transcription(
        text="\n\n".join(texts),
        segments=segments,
        duration=(segments[-1].end if timed and segments else None),
    )
