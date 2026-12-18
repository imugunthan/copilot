# docs: 01-OpenAPI-spec.md § Conventions (Chat), § Chat sessions; 03-TDD.md § Background jobs (Chat turns are not jobs); 03-Tables-and-fields.md (chat_turns)
# paths: apps/api/app/routers/sessions.py, apps/api/app/services/turns.py, apps/api/tests/unit/sessions/test_turns.py, apps/api/tests/integration/test_turns.py
# done: How to try it: on the compose stack, call postTurn from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A user turn returns 202 with the turn id". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sessions/test_turns.py.
@task:P2-CHAT-03 @phase:2 @module:chat @feature:generate-pd @area:backend @size:M
@depends:P2-CHAT-02,P1-LLM-02,P1-PLAT-05 @req:PD-01 @nfr:NFR-09
@api:postTurn @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,llm-gateway-call
Feature: Accept a user turn and queue the assistant reply
  As a product owner
  I want to send a turn and have the assistant reply start straight away
  So that the chat feels live and every turn is stored with its token counts

  @positive
  Scenario: A user turn returns 202 with the turn id
    When I POST /v1/sessions/{id}/turns with "A delivery manager approves before sending"
    Then the status is 202 with a "TurnAccepted" and the turn is stored with role "user"

  @negative
  Scenario: A turn on a closed session is a 409
    Given the session is closed
    When I POST a turn
    Then the status is 409

  @negative
  Scenario: An empty turn is a 422
    When I POST a turn with ""
    Then the status is 422 and "errors[]" names "content"

  @affected
  Scenario: Token counts and usage are recorded
    When the assistant reply completes
    Then the assistant turn has "tokens_in" and "tokens_out" and "llm_usage" is incremented

  @integration
  Scenario: Send a turn and read the session
    When I send a turn on the compose stack with the fake provider
    Then GET /v1/sessions/{id} lists my turn and the assistant turn
