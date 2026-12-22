import shutil
import subprocess
from pathlib import Path

from ..config import settings
from ..errors import AudioError


def prepare_audio(src: Path, workdir: Path) -> list[Path]:
    """Convert any audio/video file to small mono 16 kHz mp3 segments (what Whisper needs)."""
    if not shutil.which("ffmpeg"):
        raise AudioError("ffmpeg is not installed on the server")
    pattern = workdir / "part_%03d.mp3"
    cmd = [
        "ffmpeg",
        "-y",
        "-loglevel",
        "error",
        "-i",
        str(src),
        "-vn",
        "-ac",
        "1",
        "-ar",
        "16000",
        "-c:a",
        "libmp3lame",
        "-b:a",
        "32k",
        "-f",
        "segment",
        "-segment_time",
        str(settings.segment_seconds),
        "-reset_timestamps",
        "1",
        str(pattern),
    ]
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
    except subprocess.TimeoutExpired as exc:
        raise AudioError("audio conversion timed out") from exc
    parts = sorted(workdir.glob("part_*.mp3"))
    if proc.returncode != 0 or not parts:
        raise AudioError(f"could not read this audio file: {proc.stderr.strip()[:300]}")
    return parts
