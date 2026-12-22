from functools import lru_cache

from openai import OpenAI

from ..config import settings


@lru_cache
def stt_client() -> OpenAI:
    return OpenAI(base_url=settings.stt_base_url, api_key=settings.stt_api_key or "none", timeout=300, max_retries=2)


@lru_cache
def llm_client() -> OpenAI:
    return OpenAI(base_url=settings.llm_base_url, api_key=settings.llm_api_key or "none", timeout=300, max_retries=2)
