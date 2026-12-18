# docs: 02-PRD.md § Product Definition (item 6), § Status models; 01-OpenAPI-spec.md § Documents (approveVersion); 03-TDD.md § Security and tenancy (Authorisation)
# paths: apps/api/app/routers/documents.py, apps/api/app/services/approval.py, apps/api/tests/unit/documents/test_approve.py, apps/api/tests/integration/test_approve.py
# done: How to try it: on the compose stack, call approveVersion from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The product owner approves r5 and it locks". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/documents/test_approve.py.
# note: The prototype blocks Approve until every section is reviewed (Section review panel); there is no section-review field in the schema or API. OP-14.
@task:P2-PD-06 @phase:2 @module:product-definition @feature:review-and-approve-pd @area:backend @size:M
@depends:P2-PD-02,P2-REQ-02,P1-AUDIT-02 @req:PD-06 @nfr:NFR-05,NFR-06
@api:approveVersion @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Approve a PD version and unlock the next stage
  As a product owner
  I want to approve a PD revision so it is locked and the UX Prototype and Spec Pack stages open
  So that later stages build only from an approved, immutable PD

  @positive
  Scenario: The product owner approves r5 and it locks
    Given "Human PD r5" and "AI PD r5" are in review
    When I POST /v1/versions/{id}/approve
    Then the status is 200, "status" is "approved", "approvedBy" is me and r4 becomes "superseded"

  @negative
  Scenario: Only the product owner approves a PD
    Given I am a "tech_lead"
    When I approve a PD version
    Then the status is 403

  @negative
  Scenario: A failed version cannot be approved (409)
    Given the version status is "failed"
    When I approve it
    Then the status is 409

  @negative
  Scenario: An approved version cannot be approved twice
    Given r5 is approved
    When I approve it again
    Then the status is 409

  @affected
  Scenario: Approval enables the next stages and is audited
    When r5 is approved
    Then the project stage moves to "ux_prototype" and an audit event "document_version.approved" holds the skill version

  @integration
  Scenario: Approve through the real API
    When I approve a generated PD on the compose stack
    Then GET /v1/projects/{id}/documents shows it approved
