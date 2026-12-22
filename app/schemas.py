from enum import StrEnum

from pydantic import BaseModel, Field


class Task(BaseModel):
    description: str
    owner: str | None = None
    due: str | None = None


class MeetingAnalysis(BaseModel):
    """What the LLM must return."""

    source_language: str = Field("", description="ISO 639-1 code of the language spoken in the meeting")
    language: str = Field("en", description="language of the fields below (set by the server: target or source)")
    title: str = ""
    summary: str = ""
    key_points: list[str] = []
    decisions: list[str] = []
    tasks: list[Task] = []


class MeetingResult(MeetingAnalysis):
    transcript: str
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
    error: str | None = None
    error_code: str | None = None
    result: MeetingResult | None = None
