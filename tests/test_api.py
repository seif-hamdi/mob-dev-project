import subprocess

import pytest

from app.config import settings
from app.services import transcription
from tests.conftest import good_json


def test_txt_file_skips_stt(client, use_llm, monkeypatch):
    use_llm(good_json())
    monkeypatch.setattr(transcription, "stt_client", lambda: pytest.fail("STT must not be called"))
    r = client.post("/meetings", files={"file": ("notes.txt", "Bonjour à tous".encode(), "text/plain")})
    assert client.get(f"/meetings/{r.json()['id']}").json()["status"] == "done"


def test_audio_is_converted_segmented_and_transcribed(submit, use_llm, use_stt, monkeypatch, tmp_path):
    monkeypatch.setattr(settings, "segment_seconds", 5)
    wav = tmp_path / "tone.wav"
    subprocess.run(
        [
            "ffmpeg",
            "-loglevel",
            "error",
            "-f",
            "lavfi",
            "-i",
            "sine=frequency=440:duration=12",
            "-ar",
            "44100",
            str(wav),
        ],
        check=True,
    )
    use_llm(good_json())
    job = submit(files={"file": ("reunion.wav", wav.read_bytes(), "audio/wav")}, language="fr")
    assert job["status"] == "done", job
    assert len(use_stt.files) == 3
    assert job["result"]["transcript"].count("texte du segment") == 3


def test_corrupt_audio_reports_error_code(submit):
    job = submit(files={"file": ("bad.mp3", b"not audio at all", "audio/mpeg")})
    assert job["status"] == "failed" and job["error_code"] == "invalid_audio"


def test_junk_language_hint_is_ignored(client, monkeypatch):
    seen = []
    monkeypatch.setattr("app.main.run_job", lambda job, req: seen.append(req))
    client.post("/meetings", data={"transcript": "x", "language": "string"})
    client.post("/meetings", data={"transcript": "x", "language": "FR"})
    assert [r.language for r in seen] == [None, "fr"]


def test_validation_and_unknown_id(client):
    assert client.post("/meetings").status_code == 422
    assert client.get("/meetings/nope").status_code == 404
    assert client.get("/health").json()["status"] == "ok"


def test_upload_size_limit(client, monkeypatch):
    monkeypatch.setattr(settings, "max_upload_mb", 0)
    r = client.post("/meetings", files={"file": ("a.mp3", b"x" * 10, "audio/mpeg")})
    assert r.status_code == 413


def test_api_key_is_enforced_when_configured(client, use_llm, monkeypatch):
    monkeypatch.setattr(settings, "api_key", "s3cret")
    assert client.post("/meetings", data={"transcript": "x"}).status_code == 401
    assert client.post("/meetings", data={"transcript": "x"}, headers={"X-API-Key": "bad"}).status_code == 401
    use_llm(good_json())
    ok = client.post("/meetings", data={"transcript": "x"}, headers={"X-API-Key": "s3cret"})
    assert ok.status_code == 202
    assert client.get(f"/meetings/{ok.json()['id']}").status_code == 401
    assert client.get("/health").status_code == 200


def test_oldest_jobs_are_evicted(client, use_llm, monkeypatch):
    monkeypatch.setattr(settings, "max_jobs", 2)
    use_llm(*[good_json()] * 3)
    ids = [client.post("/meetings", data={"transcript": "x"}).json()["id"] for _ in range(3)]
    assert client.get(f"/meetings/{ids[0]}").status_code == 404
    assert client.get(f"/meetings/{ids[2]}").status_code == 200


def test_whisper_segments_are_shifted_by_part_and_reach_the_result(submit, use_llm, monkeypatch, tmp_path):
    from types import SimpleNamespace

    from app.services import transcription

    class TimedSTT:
        def __init__(self):
            self.n = 0
            self.audio = SimpleNamespace(transcriptions=SimpleNamespace(create=self._create))

        def _create(self, **kwargs):
            self.n += 1
            seg = {"start": 1.0, "end": 4.0, "text": f" ligne {self.n} "}
            return SimpleNamespace(text=f"ligne {self.n}", segments=[seg], duration=5.0)

    monkeypatch.setattr(transcription, "stt_client", lambda: TimedSTT())
    monkeypatch.setattr(settings, "segment_seconds", 5)
    wav = tmp_path / "tone.wav"
    subprocess.run(["ffmpeg", "-loglevel", "error", "-f", "lavfi", "-i", "sine=frequency=440:duration=12", str(wav)], check=True)
    use_llm(good_json(decisions=[{"text": "D", "quote": "ligne 2", "segment": 1}]))
    job = submit(files={"file": ("r.wav", wav.read_bytes(), "audio/wav")})
    res = job["result"]
    assert [s["start"] for s in res["segments"]] == [1.0, 6.0, 11.0]
    assert res["duration"] == 14.0
    assert res["decision_details"][0]["start"] == 6.0


def test_transcript_files_in_real_world_formats(client, use_llm):
    from app.services.text import decode_text, subtitle_to_text

    assert decode_text("Réunion à Tunis".encode("utf-16")) == "Réunion à Tunis"
    assert decode_text("\ufeffBonjour".encode("utf-8")) == "Bonjour"
    assert decode_text("café".encode("cp1252")) == "café"
    srt = "1\n00:00:01,000 --> 00:00:03,500\nBonjour à tous\n\n2\n00:00:04,000 --> 00:00:06,000\n<i>On livre vendredi</i>\n"
    vtt = "WEBVTT\n\n00:01.000 --> 00:03.500\nBonjour à tous\n\n00:04.000 --> 00:06.000\nOn livre vendredi\n"
    assert subtitle_to_text(srt) == "Bonjour à tous\nOn livre vendredi"
    assert subtitle_to_text(vtt) == "Bonjour à tous\nOn livre vendredi"

    use_llm(good_json())
    r = client.post("/meetings", files={"file": ("reunion.srt", srt.encode(), "text/plain")})
    job = client.get(f"/meetings/{r.json()['id']}").json()
    assert job["status"] == "done", job
    assert [s["text"] for s in job["result"]["segments"]] == ["Bonjour à tous", "On livre vendredi"]
