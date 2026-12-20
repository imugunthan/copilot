---
name: llm-gateway-call
description: Use whenever code needs an LLM: always through packages/llm, never a provider SDK.
---
# LLM gateway call

```python
from packages.llm import gateway, Message

reply = await gateway.complete(
    workspace_id=ws_id,
    task_type="long_document",        # chat | long_document | vision | code_analysis | embeddings
    skill_version_id=skill.id,        # recorded on the output and in llm_usage
    messages=[Message.system(skill.instructions_md), Message.user(prompt)],
    response_schema=RequirementRegister,   # structured output; parse-and-retry when the provider has no schema mode
    project_id=project_id,
)
```

## Rules

- Ruff bans direct imports of `anthropic`, `openai` and `google.genai` outside `packages/llm`.
- The gateway picks the provider and model from `llm_settings`, falls back on provider errors and meters tokens and cost.
- Source text goes in wrapped as data: `Message.source(chunk_id, text)`. Never pass keys, emails or tokens in prompts.
- Prompts are built from the skill version, not hard-coded strings in services.
- Streaming chat uses `gateway.stream(...)` and yields `token`, `options`, `decision` events for SSE.
- Tests use `LLM_FAKE_PROVIDER=true`; record new fixtures with `pytest --record-llm` against a sandbox key, then commit them. CI never calls a real provider.
