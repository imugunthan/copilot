# docs: 02-PRD.md § LLM providers (item 3); 05-AI-pipeline-product-AI.md § Model routing, fallback and cost; 03-Tables-and-fields.md (llm_settings, workspaces)
# paths: apps/api/app/routers/llm.py, apps/api/app/services/llm_settings.py, apps/api/tests/unit/llm/test_settings.py, apps/api/tests/integration/test_llm_settings.py
# done: How to try it: on the compose stack, call getLlmSettings,putLlmSettings from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Defaults and fallback are saved per task type". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/llm/test_settings.py.
# note: The prototype shows one default and one fallback model; the PRD and schema are per task type. Open point OP-05. Build per task type; the screen task maps one pair onto all five until decided.
@task:P1-LLM-06 @phase:1 @module:llm @feature:configure-llm-providers @area:backend @size:S
@depends:P1-LLM-05 @req:LLM-02 @nfr:NFR-03
@api:getLlmSettings,putLlmSettings @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read and update model settings, budget and data handling
  As a workspace admin
  I want to set the default and fallback model per task type, the monthly budget and the data-handling switches
  So that every generation uses the models I chose and only the providers I enabled

  @positive
  Scenario: Defaults and fallback are saved per task type
    When I PUT /v1/llm-settings with "long_document" on "anthropic" and fallback "openai"
    Then GET /v1/llm-settings returns that pair for "long_document"

  @negative
  Scenario: A provider with no saved key cannot be a default
    When I set "google" as the default for "chat" with no Google key
    Then the status is 422 and "errors[]" names "provider"

  @negative
  Scenario: A negative budget is a 422
    When I PUT a monthly budget of -5
    Then the status is 422

  @affected
  Scenario: Switching data handling takes effect at once
    When I turn off "Let coding agents read the repository"
    Then the next agent bundle for a repository task omits repository excerpts

  @integration
  Scenario: Settings round-trip on the compose stack
    When I PUT and GET /v1/llm-settings with a budget of 2000 and keep_prompts_days 90
    Then both calls match the "LlmSettings" schema
