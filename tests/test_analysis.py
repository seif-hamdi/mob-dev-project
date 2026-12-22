import httpx
import openai

from app.config import settings
from app.services.text import split_text
from tests.conftest import good_json


def test_text_transcript_end_to_end(submit, use_llm):
    use_llm("```json\n" + good_json() + "\n```")
    job = submit(transcript="Sami enverra le devis vendredi.")
    assert job["status"] == "done", job
    res = job["result"]
    assert res["source_language"] == "fr" and res["language"] == "fr"
    assert res["decisions"] == ["Livraison le 15"]
    assert res["tasks"][0]["owner"] == "Sami" and res["tasks"][1]["owner"] is None
    assert "## Décisions" in res["minutes_markdown"] and "Non assigné" in res["minutes_markdown"]
    assert res["transcript_translated"] is None


def test_invalid_json_is_retried_once(submit, use_llm):
    llm = use_llm("désolé, voici le résumé...", good_json())
    assert submit(transcript="x")["status"] == "done"
    assert len(llm.calls) == 2


def test_invalid_json_twice_reports_error_code(submit, use_llm):
    use_llm("nope", "still nope")
    job = submit(transcript="x")
    assert job["status"] == "failed" and job["error_code"] == "invalid_llm_output"


def test_long_transcript_is_analysed_in_parts_then_merged(submit, use_llm, monkeypatch):
    monkeypatch.setattr(settings, "chunk_chars", 100)
    text = ". ".join(f"Phrase numéro {i}" for i in range(15))
    parts = len(split_text(text, 100))
    llm = use_llm(*[good_json()] * (parts + 1))
    job = submit(transcript=text, title="Mon titre")
    assert job["result"]["title"] == "Mon titre"
    assert len(llm.calls) == parts + 1


def test_provider_failure_reports_error_code(submit, use_llm):
    use_llm(openai.APIConnectionError(request=httpx.Request("POST", "http://llm")))
    job = submit(transcript="x")
    assert job["status"] == "failed" and job["error_code"] == "provider_error"


def test_unexpected_error_does_not_leak_details(submit, use_llm):
    use_llm(KeyError("secret internals"))
    job = submit(transcript="x")
    assert job["error_code"] == "internal_error" and "secret" not in job["error"]


def test_split_text_respects_size_and_loses_nothing():
    text = "Une phrase. " * 50
    chunks = split_text(text, 80)
    assert all(len(c) <= 80 for c in chunks)
    assert " ".join(chunks).split() == text.split()
