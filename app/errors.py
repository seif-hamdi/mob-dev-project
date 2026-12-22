class PipelineError(Exception):
    """Expected failure. `code` is a stable identifier the mobile app can map to a message."""

    code = "internal_error"


class AudioError(PipelineError):
    code = "invalid_audio"


class EmptyTranscriptError(PipelineError):
    code = "empty_transcript"


class LLMOutputError(PipelineError):
    code = "invalid_llm_output"
