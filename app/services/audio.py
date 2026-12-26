import os
import shutil
import subprocess
from pathlib import Path

from ..config import settings
from ..errors import AudioError


def _find_ffmpeg() -> str | None:
    executable = shutil.which("ffmpeg")
    if executable or os.name != "nt":
        return executable

    # A terminal opened before WinGet installed ffmpeg still has the old PATH.
    local = os.environ.get("LOCALAPPDATA")
    if local:
        packages = Path(local) / "Microsoft" / "WinGet" / "Packages"
        for candidate in packages.glob("Gyan.FFmpeg.Essentials_*/ffmpeg-*/bin/ffmpeg.exe"):
            if candidate.is_file():
                return str(candidate)
    return None


def prepare_audio(src: Path, workdir: Path) -> list[Path]:
    """Convert any audio/video file to small mono 16 kHz mp3 segments (what Whisper needs)."""
    executable = _find_ffmpeg()
    if not executable:
        raise AudioError("ffmpeg is not installed on the server")
    pattern = workdir / "part_%03d.mp3"
    cmd = [
        executable,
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
