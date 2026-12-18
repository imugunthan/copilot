# docs: 02-PRD.md § Traceability, AC-14; 01-OpenAPI-spec.md § Trace (getTrace gaps, impacted, module); 08-Data-hierarchy.md § Trace chain
# paths: apps/api/app/routers/trace.py, apps/api/app/services/trace.py, apps/api/tests/unit/trace/, apps/api/tests/integration/test_trace.py
# done: How to try it: on the compose stack, call getTrace from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Each row traces source to test". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/trace/.
@task:P5-TRACE-01 @phase:5 @module:traceability @feature:traceability @area:backend @size:M
@depends:P4-TASK-06,P2-REQ-02 @req:TR-01,TR-02 @ac:AC-14
@api:getTrace @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read the trace matrix with gap filters
  As a tech lead
  I want one call that returns source, requirement, section, artifact, task and test for each requirement, with a filter for gaps and impacted rows
  So that I see what is covered and what is not

  @positive
  Scenario: Each row traces source to test
    When I GET /v1/projects/{id}/trace
    Then "PD-REQ-014" shows RFP p.12, UX-006, FR-031, API-07, ADR-004, TASK-118 and TEST-052

  @positive
  Scenario: AC-14: gaps=true lists a requirement with no task as "No task"
    Given "PD-REQ-051" has no task
    When I GET ?gaps=true
    Then "PD-REQ-051" is listed with "No task"

  @negative
  Scenario: An unknown module filter is a 422
    When I request module=unknown
    Then the status is 422

  @negative
  Scenario: A project of another workspace is a 404
    When a member of "Acme" requests the trace
    Then the status is 404

  @affected
  Scenario: Impacted=true lists rows touched by an approved CR
    Given "CR-007" is approved
    When I GET ?impacted=true
    Then "PD-REQ-014" and "PD-REQ-015" are listed

  @affected
  Scenario: The matrix uses at most 6 queries
    When the endpoint runs with the query counter
    Then assert_max_queries(6) passes

  @integration
  Scenario: Read on the compose stack
    When I read the trace after seeding
    Then the "TraceRow" schema matches
