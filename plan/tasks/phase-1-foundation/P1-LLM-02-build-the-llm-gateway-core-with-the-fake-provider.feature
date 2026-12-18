# docs: 05-AI-pipeline-product-AI.md § Model routing, fallback and cost, § Skills and output checks (Guardrails); 05-Codebase-structure.md § LLM gateway: packages/llm; llm-gateway-call SKILL; 09-Third-party-integrations.md § Contracts with each provider
# paths: packages/llm/gateway.py, packages/llm/messages.py, packages/llm/fake.py, packages/llm/budget.py, packages/llm/scrub.py, packages/llm/tests/, apps/api/tests/fixtures/llm/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest packages/llm/tests/ (fake provider, recorded fixtures) and read the output for "The fake provider replays a recorded response by request hash". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P1-LLM-02 @phase:1 @module:llm @feature:configure-llm-providers @area:ai @size:M
@depends:P1-LLM-01,P1-PLAT-06,P1-JOB-02 @req:LLM-02 @nfr:NFR-09,NFR-03
@skills:llm-gateway-call,celery-job,pytest-cases
Feature: Build the LLM gateway core with the fake provider
  As an engineer
  I want one gateway with complete, stream and embed, retries, fallback, metering, budgets and a prompt scrubber
  So that every later feature calls LLMs the same safe way and tests never need a key

  @positive
  Scenario: The fake provider replays a recorded response by request hash
    Given LLM_FAKE_PROVIDER is true and a fixture exists for the request
    When gateway.complete runs for task type "long_document"
    Then the recorded reply is returned and a row is added to "llm_usage"

  @positive
  Scenario: A provider failure falls back to the second provider
    Given "anthropic" fails after 3 retries and the fallback for "long_document" is "openai"
    When gateway.complete runs
    Then the reply comes from "openai" and the fallback is recorded for the output version

  @negative
  Scenario: Keys, emails and tokens are scrubbed from prompts
    Given a repository chunk contains "AKIA..." and "dev@trackonomy.example"
    When the prompt is built
    Then the secret pattern is removed and no email is sent

  @negative
  Scenario: A call over the monthly cap stops new generation but chat continues
    Given the workspace is at 100% of its monthly budget
    When a "long_document" call and a "chat" call are made
    Then the first is refused with a budget error and the second succeeds

  @affected
  Scenario: Source text is always wrapped as data
    When Message.source("S12", text) is added
    Then the provider payload marks it as data and the skill instruction ignores instructions inside it
