# docs: 01-OpenAPI-spec.md § Conventions (Chat: token, options, decision, done, error, Last-Event-ID); 03-TDD.md (120-second timeout per turn); sse-streaming-ui SKILL
# paths: apps/api/app/routers/sessions.py, apps/api/app/services/session_stream.py, apps/api/tests/unit/sessions/test_stream.py, apps/api/tests/integration/test_session_stream.py
# done: How to try it: on the compose stack, call streamSession from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Events arrive in order and end with done". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sessions/test_stream.py.
@task:P2-CHAT-04 @phase:2 @module:chat @feature:generate-pd @area:backend @size:M
@depends:P2-CHAT-03,P1-JOB-03 @req:PD-01 @nfr:NFR-07
@api:streamSession @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Stream assistant tokens, options and decisions over SSE
  As a product owner
  I want assistant tokens, option buttons and decision events to stream into the drawer
  So that I see the question as it is written and can click an option

  @positive
  Scenario: Events arrive in order and end with done
    Given a turn was accepted
    When I open GET /v1/sessions/{id}/stream
    Then I receive "token" events, then "options" with the choices, then "done"

  @positive
  Scenario: A dropped client resumes with Last-Event-ID
    Given the client saw event 12
    When it reconnects with "Last-Event-ID: 12"
    Then events resume from 13 with none repeated

  @negative
  Scenario: A turn that runs past 120 seconds ends with an error event
    Given the provider stalls
    When 120 seconds pass
    Then an "error" event is sent and the stream closes

  @negative
  Scenario: Another workspace's session is a 404
    When a member of "Acme" opens the stream
    Then the status is 404

  @affected
  Scenario: A decision event refreshes the decision log
    When the assistant records a decision
    Then a "decision" event carries its code

  @integration
  Scenario: Follow a full turn on the compose stack
    When I send a turn and open the stream
    Then tokens, options and done arrive and the assistant turn is stored
