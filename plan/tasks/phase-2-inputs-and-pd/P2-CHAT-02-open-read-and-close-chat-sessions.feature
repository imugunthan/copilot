# docs: 02-PRD.md § Product Definition (items 1, 2); 01-OpenAPI-spec.md § Chat sessions; 03-Tables-and-fields.md (chat_sessions)
# paths: apps/api/app/routers/sessions.py, apps/api/app/services/sessions.py, apps/api/app/schemas/sessions.py, apps/api/tests/unit/sessions/, apps/api/tests/integration/test_sessions.py
# done: How to try it: on the compose stack, call createSession,getSession,closeSession from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A PD clarification session starts with the active PD skill". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sessions/.
@task:P2-CHAT-02 @phase:2 @module:chat @feature:generate-pd @area:backend @size:M
@depends:P2-CHAT-01,P2-SKL-02,P1-AUTH-05 @req:PD-01
@api:createSession,getSession,closeSession @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Open, read and close chat sessions
  As a product owner
  I want to open a clarification session with the PD skill, read its turns and close it
  So that the chat is stored and Generate only follows a closed session

  @positive
  Scenario: A PD clarification session starts with the active PD skill
    When I POST /v1/projects/{id}/sessions with kind "pd_clarification"
    Then the status is 201 and the session records skill "pd-discovery" v3 and the "chat" model

  @negative
  Scenario: A second open session for the same document type is a 409
    Given an open "spec_pack" session for "tdd"
    When I open another for "tdd"
    Then the status is 409

  @negative
  Scenario: Closing a closed session is a 409
    Given the session is closed
    When I POST /close again
    Then the status is 409

  @negative
  Scenario: A session of another workspace is a 404
    When a member of "Acme" GETs the session
    Then the status is 404

  @affected
  Scenario: Unanswered questions stay open as deferred when the session closes
    Given 2 questions were not answered in the session
    When I close it
    Then both become "deferred" and the response lists them

  @integration
  Scenario: Open and close on the compose stack
    When I open a session, read it and close it
    Then each response matches the "ChatSession" schema
