from app.config import settings
from tests.conftest import good_json


def test_target_language_translates_everything(submit, use_llm):
    llm = use_llm(good_json(language="ar"), "نص مترجم")
    job = submit(transcript="Sami enverra le devis vendredi.", target_language="ar")
    res = job["result"]
    assert job["status"] == "done", job
    assert res["source_language"] == "fr" and res["language"] == "ar" and res["target_language"] == "ar"
    assert res["transcript"].startswith("Sami") and res["transcript_translated"] == "نص مترجم"
    assert "## القرارات" in res["minutes_markdown"]
    assert "Arabic" in llm.calls[0]["messages"][0]["content"]
    assert "Arabic" in llm.calls[1]["messages"][0]["content"]


def test_no_translation_when_already_in_target_language(submit, use_llm):
    llm = use_llm(good_json())
    res = submit(transcript="Bonjour", target_language="fr")["result"]
    assert res["transcript_translated"] is None and len(llm.calls) == 1


def test_long_transcript_is_translated_in_pieces(submit, use_llm, monkeypatch):
    monkeypatch.setattr(settings, "translate_chunk_chars", 50)
    text = ". ".join(f"Phrase numéro {i}" for i in range(8))
    llm = use_llm(good_json(), "A", "B", "C", "D", "E", "F", "G", "H", "I", "J")
    res = submit(transcript=text, target_language="en")["result"]
    assert len(llm.calls) > 2 and res["transcript_translated"].startswith("A\n\nB")


def test_unsupported_target_language_is_rejected(client):
    r = client.post("/meetings", data={"transcript": "x", "target_language": "xx"})
    assert r.status_code == 422 and "ar" in r.json()["detail"]


def test_languages_endpoint(client):
    langs = client.get("/languages").json()
    assert {"code": "ar", "name": "العربية"} in langs and len(langs) == 6
