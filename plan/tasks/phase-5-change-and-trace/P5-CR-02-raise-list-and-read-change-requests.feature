# docs: 02-PRD.md § Change requests (item 1); 01-OpenAPI-spec.md § Change requests; 10-Screen-summaries.md § 09 · Change requests
# paths: apps/api/app/routers/change_requests.py, apps/api/app/services/change_requests.py, apps/api/tests/unit/change_requests/, apps/api/tests/integration/test_change_requests.py
# done: How to try it: on the compose stack, call listChangeRequests,createChangeRequest,getChangeRequest from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Raising a CR against an approved TDD returns CR-xxx and a job". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/change_requests/.
@task:P5-CR-02 @phase:5 @module:change-requests @feature:change-requests @area:backend @size:M
@depends:P5-CR-01,P1-AUDIT-02 @req:CR-01
@api:listChangeRequests,createChangeRequest,getChangeRequest @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Raise, list and read change requests
  As an engineer
  I want to raise a change request against any approved document version and read the list
  So that a change to an approved document goes through review, not an edit

  @positive
  Scenario: Raising a CR against an approved TDD returns CR-xxx and a job
    Given "TDD r3" is approved
    When I POST /v1/projects/{id}/change-requests with title "Escalate after 48 hours", the target version and a reason
    Then the status is 201 with code like "CR-008" and status "submitted"

  @negative
  Scenario: A draft version cannot be the target (409)
    Given "PD r5" is only a draft
    When I raise a CR against it
    Then the status is 409

  @negative
  Scenario: A reviewer can read but not raise
    Given I am a "reviewer"
    When I POST a change request
    Then the status is 403 and GET returns 200

  @affected
  Scenario: The list shows status and the document targeted
    When I GET /v1/projects/{id}/change-requests
    Then CR-005 to CR-009 list with status and target and the Overview badge count matches

  @integration
  Scenario: Raise and read on the compose stack
    When I raise and open a CR
    Then the "ChangeRequest" schema matches
