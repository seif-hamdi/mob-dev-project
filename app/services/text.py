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
