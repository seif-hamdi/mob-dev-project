import json
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis, transcription, translation

GOOD = {
    "source_language": "fr",
    "title": "Point projet",
    "summary": "On a revu le planning.",
    "key_points": ["Planning"],
    "decisions": ["Livraison le 15"],
    "tasks": [
        {"description": "Envoyer le devis", "owner": "Sami", "due": "vendredi"},
        {"description": "Réserver la salle", "owner": None, "due": None},
    ],
}


class FakeLLM:
    """Stands in for the OpenAI client: replays scripted answers, records every call."""

    def __init__(self, *answers):
        self.answers, self.calls = list(answers), []
        self.chat = SimpleNamespace(completions=SimpleNamespace(create=self._create))

    def _create(self, **kwargs):
        self.calls.append(kwargs)
        answer = self.answers.pop(0)
        if isinstance(answer, Exception):
            raise answer
        return SimpleNamespace(choices=[SimpleNamespace(message=SimpleNamespace(content=answer))])


class FakeSTT:
    def __init__(self):
        self.files = []
        self.audio = SimpleNamespace(transcriptions=SimpleNamespace(create=self._create))

    def _create(self, **kwargs):
        self.files.append(kwargs["file"][0])
        return f"texte du segment {len(self.files)}"


@pytest.fixture(autouse=True)
def forbid_real_ai(monkeypatch):
    """Safety net: a test that forgets its fakes must fail instead of calling a real provider."""

    def blocked():
        raise AssertionError("test tried to reach a real AI provider")

    for module, name in ((analysis, "llm_client"), (translation, "llm_client"), (transcription, "stt_client")):
        monkeypatch.setattr(module, name, blocked)


@pytest.fixture
def client():
    return TestClient(app)


@pytest.fixture
def use_llm(monkeypatch):
    def install(*answers):
        llm = FakeLLM(*answers)
        for module in (analysis, translation):
            monkeypatch.setattr(module, "llm_client", lambda: llm)
        return llm

    return install


@pytest.fixture
def use_stt(monkeypatch):
    stt = FakeSTT()
    monkeypatch.setattr(transcription, "stt_client", lambda: stt)
    return stt


@pytest.fixture
def submit(client):
    """POST /meetings then return the finished job (background tasks run before the response returns)."""

    def go(files=None, **form):
        r = client.post("/meetings", data=form, files=files)
        assert r.status_code == 202, r.text
        return client.get(f"/meetings/{r.json()['id']}").json()

    return go


def good_json(**overrides):
    return json.dumps({**GOOD, **overrides})
