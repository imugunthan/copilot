# docs: 02-PRD.md § Change requests (item 3); 01-OpenAPI-spec.md § Change requests (decideChangeRequest); 03-TDD.md § Security and tenancy (Authorisation)
# paths: apps/api/app/routers/change_requests.py, apps/api/app/services/cr_decision.py, apps/api/tests/unit/change_requests/test_decide.py, apps/api/tests/integration/test_cr_decide.py
# done: How to try it: on the compose stack, call decideChangeRequest from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The owner approves CR-007 with a reason". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/change_requests/test_decide.py.
# note: The PRD says the owners of the affected documents approve; the prototype shows the decision panel to the product owner (OP-27). Build: owner of the target document, with a workspace-admin override.
@task:P5-CR-05 @phase:5 @module:change-requests @feature:change-requests @area:backend @size:M
@depends:P5-CR-04,P1-AUDIT-02 @req:CR-03
@api:decideChangeRequest @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Approve or reject a change request
  As a product owner
  I want to approve or reject a change request with a reason
  So that only decided changes reach the documents

  @positive
  Scenario: The owner approves CR-007 with a reason
    Given "CR-007" targets "PD r4" owned by the product owner
    When I POST /v1/change-requests/{id}/decision with "approve" and reason "Client agreed on 9 Dec"
    Then the status is 200 and "CR-007" is "approved" with my name

  @positive
  Scenario: Rejecting keeps the documents unchanged
    When I decide "reject" with reason "Out of scope"
    Then "CR-007" is "rejected" and no version is created

  @negative
  Scenario: A decision without a reason is a 422
    When I decide with no reason
    Then the status is 422

  @negative
  Scenario: A person who does not own the target document cannot decide (403)
    Given I am the "tech lead" and the target is a PD
    When I decide
    Then the status is 403

  @affected
  Scenario: Approval is audited and queues the apply step
    When I approve
    Then an audit event "change_request.approved" exists and the apply job is queued

  @integration
  Scenario: Decide on the compose stack
    When I approve a CR
    Then GET shows status "approved"
