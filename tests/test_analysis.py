import httpx
import openai

from app.config import settings
from app.services.analysis import _chunks
from app.services.text import segments_from_text, split_text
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
    text = "\n".join(f"Phrase numéro {i}" for i in range(15))
    parts = len(_chunks(segments_from_text(text), 100))
    assert parts > 1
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


def test_decisions_and_tasks_get_quote_segment_and_time(submit, use_llm):
    answer = good_json(
        decisions=[{"text": "Livraison le 15", "quote": "on livre le quinze", "segment": 1}],
        tasks=[{"description": "Envoyer le devis", "owner": "Sami", "due": None, "quote": "Sami enverra le devis", "segment": 7}],
        participants=["Sami"],
        open_questions=["Qui paie ?"],
    )
    use_llm(answer)
    job = submit(transcript="Bonjour à tous.\nOn livre le quinze.\nSami enverra le devis.")
    res = job["result"]
    assert res["decisions"] == ["Livraison le 15"]  # plain texts still there
    assert res["decision_details"][0]["segment"] == 1
    # segment 7 does not exist: the quote is searched in the transcript instead
    assert res["tasks"][0]["segment"] == 2
    assert res["participants"] == ["Sami"] and res["open_questions"] == ["Qui paie ?"]
    assert [s["text"] for s in res["segments"]] == ["Bonjour à tous.", "On livre le quinze.", "Sami enverra le devis."]
    assert res["tasks"][0]["start"] is None  # text import: no times
    assert job["progress"] == 1.0
