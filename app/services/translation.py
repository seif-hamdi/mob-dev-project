from ..config import settings
from .languages import english_name
from .providers import llm_client
from .text import split_text


def translate_text(text: str, target: str) -> str:
    """Translate a (possibly long) transcript, piece by piece, into the target language."""
    system = (
        f"You are a professional translator. Translate the user's text into {english_name(target)}. "
        "Keep the meaning, the tone and every name unchanged. Do not summarize, add or omit anything. "
        "Reply with the translation only."
    )
    parts = []
    for chunk in split_text(text, settings.translate_chunk_chars):
        resp = llm_client().chat.completions.create(
            model=settings.llm_model,
            temperature=0.1,
            messages=[{"role": "system", "content": system}, {"role": "user", "content": chunk}],
        )
        parts.append((resp.choices[0].message.content or "").strip())
    return "\n\n".join(p for p in parts if p)
