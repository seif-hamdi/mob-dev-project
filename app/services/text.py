import re

from ..schemas import Segment


def split_text(text: str, size: int) -> list[str]:
    """Cut a long text in pieces of at most `size` characters, preferably at line or sentence ends."""
    chunks, rest = [], text
    while len(rest) > size:
        cut = max(rest.rfind("\n", 0, size), rest.rfind(". ", 0, size))
        cut = cut + 1 if cut > size // 2 else size
        chunks.append(rest[:cut].strip())
        rest = rest[cut:]
    if rest.strip():
        chunks.append(rest.strip())
    return chunks


def segments_from_text(text: str, max_len: int = 280) -> list[Segment]:
    """Cut a plain transcript into lines (no times): by line break, and long blocks by sentence groups."""
    out: list[str] = []
    for block in (b.strip() for b in text.splitlines()):
        if not block:
            continue
        if len(block) <= max_len:
            out.append(block)
            continue
        sentences = re.split(r"(?<=[.!?\u061f])\s+", block)
        sentences = [x[i : i + max_len] for x in sentences for i in range(0, len(x) or 1, max_len)]
        current = ""
        for sentence in sentences:
            if current and len(current) + len(sentence) + 1 > max_len:
                out.append(current)
                current = sentence
            else:
                current = f"{current} {sentence}".strip()
        if current:
            out.append(current)
    return [Segment(text=line) for line in out]


def decode_text(raw: bytes) -> str:
    """Bytes of a transcript file -> text. Handles the encodings people really have: UTF-8 (with or without BOM),
    UTF-16 (Windows Notepad's "Unicode") and, as a last resort, Windows-1252 (old French files)."""
    if raw.startswith((b"\xff\xfe", b"\xfe\xff")):
        return raw.decode("utf-16", errors="replace")
    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        return raw.decode("cp1252", errors="replace")


_CUE_TIME = re.compile(r"^\s*(\d{1,2}:)?\d{1,2}:\d{2}[.,]\d{1,3}\s*-->\s*(\d{1,2}:)?\d{1,2}:\d{2}[.,]\d{1,3}.*$")


def subtitle_to_text(text: str) -> str:
    """.srt / .vtt subtitles -> plain lines: drops the WEBVTT header, cue numbers, time ranges and <tags>."""
    lines = []
    for line in text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.upper().startswith(("WEBVTT", "NOTE")) or stripped.isdigit():
            continue
        if _CUE_TIME.match(stripped):
            continue
        lines.append(re.sub(r"<[^>]+>", "", stripped))
    return "\n".join(lines)
