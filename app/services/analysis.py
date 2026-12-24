import json
import re
from typing import Callable

from openai import BadRequestError

from ..config import settings
from ..errors import LLMOutputError
from ..schemas import Decision, MeetingAnalysis, Segment, Task
from .languages import english_name
from .providers import llm_client
from .text import segments_from_text, split_text

SYSTEM = """You analyse meeting transcripts. Every transcript line starts with [n], its line number.
Reply with ONE JSON object and nothing else:
{
  "source_language": "ISO 639-1 code of the language spoken in the transcript",
  "title": "short title of the meeting",
  "summary": "5-8 sentence summary",
  "key_points": ["main topics discussed"],
  "participants": ["names of people who spoke or were named"],
  "decisions": [{"text": "...", "quote": "words copied from the transcript", "segment": 12}],
  "tasks": [{"description": "...", "owner": "name or null", "due": "deadline as said (weekday, date or relative, e.g. Friday), or null",
             "quote": "words copied from the transcript", "segment": 12}],
  "open_questions": ["questions left unanswered"]
}
Rules:
- OUTPUT_RULE
- Use only what is in the transcript. Never invent decisions, tasks, names or dates.
- "quote" is copied word for word from ONE transcript line (in the language it was spoken) and "segment" is that line's number n.
- "owner" is a person explicitly named for that task, otherwise null. "due" likewise. Keep person names unchanged.
- A decision is something agreed, not something merely discussed. Empty lists are fine."""

REDUCE = """You receive partial analyses (JSON) of consecutive parts of ONE meeting.
Merge them into a single analysis with the same JSON format (keep "source_language"): one coherent summary,
deduplicated key points, participants, decisions, tasks and open questions. Keep every "quote" and "segment"
exactly as given. Keep the language of the inputs. Add nothing new."""


def _system(target: str | None) -> str:
    if target:
        rule = (
            f"Write every text field (title, summary, key_points, decisions, task descriptions, due) in "
            f"{english_name(target)}, translating from the transcript language when needed. "
            f"This includes \"due\": translate weekdays, months and words like tomorrow or next week "
            f"(\"Friday\" becomes its {english_name(target)} word). Only names of people stay unchanged."
        )
    else:
        rule = "Write every text field in the SAME language as the transcript."
    return SYSTEM.replace("OUTPUT_RULE", rule)


def _parse(raw: str) -> MeetingAnalysis:
    text = re.sub(r"^```(?:json)?|```$", "", raw.strip(), flags=re.MULTILINE).strip()
    start, end = text.find("{"), text.rfind("}")
    if start == -1 or end == -1:
        raise ValueError("no JSON object in LLM answer")
    data = json.loads(text[start : end + 1])
    # Decisions may come as plain strings or as objects with a quote; keep both views.
    details = [Decision.model_validate({"text": d} if isinstance(d, str) else d) for d in data.get("decisions") or []]
    data["decisions"] = [d.text for d in details]
    data["decision_details"] = [d.model_dump() for d in details]
    return MeetingAnalysis.model_validate(data)


def _link_to_segments(result: MeetingAnalysis, segments: list[Segment]) -> None:
    """Make 'segment' and 'start' trustworthy: the LLM's number is checked against the quote."""

    def locate(quote: str | None, number: int | None) -> int | None:
        if number is not None and 0 <= number < len(segments):
            if not quote or quote.lower()[:40] in segments[number].text.lower():
                return number
        if quote:
            needle = quote.lower().strip()[:40]
            for i, seg in enumerate(segments):
                if needle and needle in seg.text.lower():
                    return i
        return number if number is not None and 0 <= number < len(segments) else None

    for item in (*result.decision_details, *result.tasks):
        item.segment = locate(item.quote, item.segment)
        item.start = segments[item.segment].start if item.segment is not None else None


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


def _numbered(segments: list[Segment], first: int) -> str:
    return "\n".join(f"[{first + i}] {seg.text}" for i, seg in enumerate(segments))


def _chunks(segments: list[Segment], size: int) -> list[tuple[int, list[Segment]]]:
    """Groups of consecutive segments of at most `size` characters, with the number of the first one."""
    groups, current, first, length = [], [], 0, 0
    for i, seg in enumerate(segments):
        if current and length + len(seg.text) > size:
            groups.append((first, current))
            current, first, length = [], i, 0
        current.append(seg)
        length += len(seg.text) + 8
    if current:
        groups.append((first, current))
    return groups


def analyze_transcript(
    transcript: str,
    title_hint: str | None = None,
    target_language: str | None = None,
    segments: list[Segment] | None = None,
    on_chunk: Callable[[int, int], None] | None = None,
) -> MeetingAnalysis:
    system = _system(target_language)
    hint = f"Meeting title given by the user: {title_hint}\n\n" if title_hint else ""
    segments = segments or segments_from_text(transcript)
    groups = _chunks(segments, settings.chunk_chars)
    if len(groups) == 1:
        result = _ask(system, f"{hint}Transcript:\n{_numbered(segments, 0)}")
        if on_chunk:
            on_chunk(1, 1)
    else:
        partials = []
        for n, (first, part) in enumerate(groups, 1):
            partials.append(_ask(system, f"{hint}Transcript (part {n}/{len(groups)}):\n{_numbered(part, first)}"))
            if on_chunk:
                on_chunk(n, len(groups))
        dumped = []
        for p in partials:
            d = p.model_dump(exclude={"decision_details", "language"})
            d["decisions"] = [x.model_dump(exclude={"start"}) for x in p.decision_details]
            d["tasks"] = [{k: v for k, v in t.items() if k != "start"} for t in d["tasks"]]
            dumped.append(d)
        result = _ask(REDUCE, json.dumps(dumped, ensure_ascii=False))
    _link_to_segments(result, segments)
    result.source_language = result.source_language.strip().lower()[:2]
    result.language = target_language or result.source_language or "en"
    if title_hint:
        result.title = title_hint
    return result
