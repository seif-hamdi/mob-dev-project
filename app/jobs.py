"""In-memory job store. Enough for a single-process server; the mobile app keeps the history."""

import threading
import uuid
from dataclasses import dataclass

from .config import settings
from .schemas import JobView, MeetingResult, Status


@dataclass
class Job:
    id: str
    status: Status = Status.queued
    stage: str | None = None
    progress: float = 0.0
    error: str | None = None
    error_code: str | None = None
    result: MeetingResult | None = None

    def view(self) -> JobView:
        return JobView(
            id=self.id,
            status=self.status,
            stage=self.stage,
            progress=self.progress,
            error=self.error,
            error_code=self.error_code,
            result=self.result,
        )


_jobs: dict[str, Job] = {}
_lock = threading.Lock()


def create() -> Job:
    job = Job(id=uuid.uuid4().hex)
    with _lock:
        _jobs[job.id] = job
        while len(_jobs) > settings.max_jobs:
            del _jobs[next(iter(_jobs))]
    return job


def get(job_id: str) -> Job | None:
    with _lock:
        return _jobs.get(job_id)
