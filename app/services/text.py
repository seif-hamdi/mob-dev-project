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
