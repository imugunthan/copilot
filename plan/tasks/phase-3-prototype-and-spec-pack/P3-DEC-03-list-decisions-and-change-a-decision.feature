# docs: 02-PRD.md § Spec Pack (item 2); 01-OpenAPI-spec.md § Decisions; 03-Tables-and-fields.md (decisions)
# paths: apps/api/app/routers/decisions.py, apps/api/app/services/decisions.py, apps/api/tests/unit/decisions/, apps/api/tests/integration/test_decisions.py
# done: How to try it: on the compose stack, call listDecisions,updateDecision from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The log lists decisions with options, choice, reason and owner". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/decisions/.
@task:P3-DEC-03 @phase:3 @module:decisions @feature:spec-pack-sessions @area:backend @size:M
@depends:P3-DEC-01,P1-AUDIT-02 @req:SP-02
@api:listDecisions,updateDecision @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List decisions and change a decision
  As a tech lead
  I want to list the decision log and change a decision's choice, reason or owner
  So that the ADR always shows the current decision and its history

  @positive
  Scenario: The log lists decisions with options, choice, reason and owner
    When I GET /v1/projects/{id}/decisions
    Then "D-004" and "D-005" are listed with their fields

  @positive
  Scenario: Changing a choice records who and why
    When I PATCH "D-004" with option "SQS" and reason "Client runs on AWS only"
    Then the decision shows the new choice and an audit event "decision.updated" exists

  @negative
  Scenario: A reviewer cannot change a decision
    Given I am a "reviewer"
    When I PATCH a decision
    Then the status is 403

  @negative
  Scenario: A reason shorter than 3 characters is a 422
    When I PATCH with reason "ab"
    Then the status is 422

  @affected
  Scenario: Changing a decision flags its document as needing regeneration
    When "D-004" changes after the TDD was generated
    Then the TDD shows "Decision changed" on the Spec Pack screen

  @integration
  Scenario: Update on the compose stack
    When I change a decision
    Then GET /v1/projects/{id}/decisions shows it
