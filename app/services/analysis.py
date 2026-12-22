import json
import re

from openai import BadRequestError

from ..config import settings
from ..errors import LLMOutputError
from ..schemas import MeetingAnalysis
from .languages import english_name
from .providers import llm_client
from .text import split_text

SYSTEM = """You analyse meeting transcripts. Reply with ONE JSON object and nothing else:
{
  "source_language": "ISO 639-1 code of the language spoken in the transcript",
  "title": "short title of the meeting",
  "summary": "5-8 sentence summary",
  "key_points": ["main topics discussed"],
  "decisions": ["each decision that was actually taken"],
  "tasks": [{"description": "...", "owner": "name or null", "due": "deadline as said, or null"}]
}
Rules:
- OUTPUT_RULE
- Use only what is in the transcript. Never invent decisions, tasks, names or dates.
- "owner" is a person explicitly named for that task, otherwise null. "due" likewise. Keep person names unchanged.
- A decision is something agreed, not something merely discussed. Empty lists are fine."""

REDUCE = """You receive partial analyses (JSON) of consecutive parts of ONE meeting.
Merge them into a single analysis with the same JSON format (keep "source_language"): one coherent summary,
deduplicated key points, decisions and tasks. Keep the language of the inputs. Add nothing new."""


def _system(target: str | None) -> str:
    if target:
        rule = (
            f"Write every text field (title, summary, key_points, decisions, task descriptions, due) in "
            f"{english_name(target)}, translating from the transcript language when needed."
        )
    else:
        rule = "Write every text field in the SAME language as the transcript."
    return SYSTEM.replace("OUTPUT_RULE", rule)


def _parse(raw: str) -> MeetingAnalysis:
    text = re.sub(r"^```(?:json)?|```$", "", raw.strip(), flags=re.MULTILINE).strip()
    start, end = text.find("{"), text.rfind("}")
    if start == -1 or end == -1:
        raise ValueError("no JSON object in LLM answer")
    return MeetingAnalysis.model_validate(json.loads(text[start : end + 1]))


def _ask(system: str, user: str) -> MeetingAnalysis:
    messages = [{"role": "system", "content": system}, {"role": "user", "content": user}]
    last_error: Exception | None = None
    for _ in range(2):
        try:
            try:
                resp = llm_client().chat.completions.create(
                    model=settings.llm_model,
                    messages=messages,
                    temperature=0.2,
                    response_format={"type": "json_object"},
                )
            except BadRequestError:
                resp = llm_client().chat.completions.create(
                    model=settings.llm_model, messages=messages, temperature=0.2
                )
            return _parse(resp.choices[0].message.content or "")
        except (ValueError, json.JSONDecodeError) as exc:
            last_error = exc
            messages.append({"role": "user", "content": "Invalid JSON. Reply again with the JSON object only."})
    raise LLMOutputError(f"LLM did not return valid JSON: {last_error}")


def analyze_transcript(
    transcript: str, title_hint: str | None = None, target_language: str | None = None
) -> MeetingAnalysis:
    system = _system(target_language)
    hint = f"Meeting title given by the user: {title_hint}\n\n" if title_hint else ""
    chunks = split_text(transcript, settings.chunk_chars)
    if len(chunks) == 1:
        result = _ask(system, f"{hint}Transcript:\n{chunks[0]}")
    else:
        partials = [_ask(system, f"{hint}Transcript (part {i}/{len(chunks)}):\n{c}") for i, c in enumerate(chunks, 1)]
        result = _ask(REDUCE, json.dumps([p.model_dump() for p in partials], ensure_ascii=False))
    result.source_language = result.source_language.strip().lower()[:2]
    result.language = target_language or result.source_language or "en"
    if title_hint:
        result.title = title_hint
    return result
