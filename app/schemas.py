from enum import StrEnum

from pydantic import BaseModel, Field


class Segment(BaseModel):
    """One line of the transcript. Times are seconds into the recording (None for text imports)."""

    start: float | None = None
    end: float | None = None
    text: str


class Decision(BaseModel):
    text: str
    quote: str | None = None  # words from the transcript that support it
    segment: int | None = None  # index into MeetingResult.segments
    start: float | None = None  # seconds into the recording, taken from that segment


class Task(BaseModel):
    description: str
    owner: str | None = None
    due: str | None = None
    quote: str | None = None
    segment: int | None = None
    start: float | None = None


class MeetingAnalysis(BaseModel):
    """What the LLM must return."""

    source_language: str = Field("", description="ISO 639-1 code of the language spoken in the meeting")
    language: str = Field("en", description="language of the fields below (set by the server: target or source)")
    title: str = ""
    summary: str = ""
    key_points: list[str] = []
    decisions: list[str] = []  # plain texts, kept for older clients
    decision_details: list[Decision] = []  # same decisions with quote, segment and time
    tasks: list[Task] = []
    participants: list[str] = []
    open_questions: list[str] = []


class MeetingResult(MeetingAnalysis):
    transcript: str
    segments: list[Segment] = []  # the transcript line by line, with times when it came from audio
    duration: float | None = None  # seconds, audio only
    minutes_markdown: str
    target_language: str | None = None
    transcript_translated: str | None = None


class Status(StrEnum):
    queued = "queued"
    processing = "processing"
    done = "done"
    failed = "failed"


class JobView(BaseModel):
    id: str
    status: Status
    stage: str | None = None
    progress: float = 0.0  # 0..1, for a progress bar
    error: str | None = None
    error_code: str | None = None
    result: MeetingResult | None = None
