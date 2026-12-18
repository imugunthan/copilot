# docs: 04-ADR-log.md § ADR-004; 09-Third-party-integrations.md (Anthropic API, OpenAI API rows, § Contracts with each provider); 05-AI-pipeline-product-AI.md § Model routing
# paths: packages/llm/adapters/anthropic.py, packages/llm/adapters/openai.py, packages/llm/tests/test_adapters_a.py
# done: How to try it: run pytest packages/llm/tests/test_adapters_a.py (fake provider, recorded fixtures) and read the output for "Both adapters return the same normalised reply". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: ADR-004 is Proposed, not Accepted. See Open point OP-02. The adapter interface is the same either way.
@task:P1-LLM-03 @phase:1 @module:llm @feature:configure-llm-providers @area:ai @size:M
@depends:P1-LLM-02 @nfr:NFR-03
@skills:llm-gateway-call,pytest-cases
Feature: Add the Anthropic and OpenAI adapters
  As an engineer
  I want gateway adapters for Anthropic Claude and OpenAI with streaming, structured output and token counting
  So that chat, documents, vision and embeddings can run on the two most common providers

  @positive
  Scenario: Both adapters return the same normalised reply
    Given the same prompt through the "anthropic" and "openai" adapters with recorded HTTP
    When gateway.complete runs for each
    Then each returns text, tokens in, tokens out and cost in the gateway shape

  @positive
  Scenario: Structured output uses the provider schema mode
    Given a response schema "RequirementRegister"
    When the adapter calls the provider
    Then the schema is sent in the provider's JSON schema mode

  @negative
  Scenario: A 5xx, timeout or rate limit is a transient error
    When the provider answers 529 or times out at 120 seconds
    Then the adapter raises a transient error that the gateway retries

  @negative
  Scenario: A 401 from the provider is not retried
    When the provider answers 401
    Then the adapter raises a configuration error and the key status shows failed

  @affected
  Scenario: Usage lands in llm_usage with the right day and model
    When a streamed chat completes with 1,204 tokens in and 311 out
    Then the daily row for the project, provider and model is incremented by those amounts
