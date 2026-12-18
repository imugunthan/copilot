# docs: 02-PRD.md § LLM providers (items 1, 2); 01-OpenAPI-spec.md § LLM providers; 03-TDD.md § Security and tenancy (Secrets); 02-PRD.md § Acceptance criteria (AC-15)
# paths: apps/api/app/routers/llm.py, apps/api/app/services/llm_providers.py, apps/api/app/schemas/llm.py, apps/api/tests/unit/llm/, apps/api/tests/integration/test_llm_providers.py
# done: Security-sensitive: reviewed by the tech lead
# done: How to try it: on the compose stack, call listProviders,putProviderKey,removeProviderKey,testProvider from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A key is tested, encrypted and saved". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/llm/.
@task:P1-LLM-05 @phase:1 @module:llm @feature:configure-llm-providers @area:backend @size:M
@depends:P1-LLM-04,P1-AUTH-05,P1-AUDIT-02,P1-PLAT-06 @req:LLM-01 @ac:AC-15 @nfr:NFR-02,NFR-05
@api:listProviders,putProviderKey,removeProviderKey,testProvider @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Add, test and remove provider keys
  As a workspace admin
  I want to save a provider key after a connection test and see only its last four characters
  So that the key never leaves the server and nobody can read it back

  @positive
  Scenario: A key is tested, encrypted and saved
    Given I am the workspace admin of "Reckonsys"
    When I PUT /v1/llm-providers/openai with a valid key ending "3F9c"
    Then the status is 200 and "keyLast4" is "3F9c"
    And the "lastTestPassed" field is true

  @positive
  Scenario: AC-15: only the last four characters are ever shown
    Given the admin saved an OpenAI key
    When anyone opens LLM providers or calls GET /v1/llm-providers
    Then only "keyLast4" is returned and no response field contains the key

  @negative
  Scenario: A key that fails its test is not saved
    When I PUT a key the provider rejects with 401
    Then the status is 422 and no row is written

  @negative
  Scenario: A non-admin gets 403 on every provider route
    Given I am a member without the admin role
    When I call GET, PUT, DELETE and POST test on /v1/llm-providers
    Then each answers 403

  @negative
  Scenario: Removing the only default provider is a 409
    Given "anthropic" is the default and the fallback for "long_document"
    When I DELETE /v1/llm-providers/anthropic
    Then the status is 409

  @affected
  Scenario: A key change is audited without the key
    When a key is added and removed
    Then two audit events hold "key_last4" and no secret

  @integration
  Scenario: Add, test and remove on the compose stack
    Given the fake provider accepts the key "sk-test-3F9c"
    When I PUT, test and DELETE the OpenAI provider
    Then each response matches the "LlmProvider" schema
