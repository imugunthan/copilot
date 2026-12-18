# docs: 02-PRD.md § Spec Pack, § Status models; 01-OpenAPI-spec.md § Spec Pack (approveSpecPack)
# paths: apps/api/app/routers/spec_pack.py, apps/api/app/services/spec_pack_approval.py, apps/api/tests/unit/spec_pack/test_approve.py, apps/api/tests/integration/test_spec_pack_approve.py
# done: How to try it: on the compose stack, call approveSpecPack from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Approval publishes r4 and supersedes r3". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/spec_pack/test_approve.py.
# note: Approver differs between documents: PRD says tech lead, the contract says tech lead and product owner, summary 08 says engineering lead and product owner (OP-21). Build the contract: both roles.
@task:P3-SPEC-05 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:backend @size:M
@depends:P3-SPEC-04,P1-AUDIT-02 @req:SP-05 @nfr:NFR-05,NFR-06
@api:approveSpecPack @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Approve and publish a Spec Pack revision
  As a tech lead
  I want to approve a Spec Pack revision so it is published and can feed artifacts
  So that engineering builds only from an approved Spec Pack

  @positive
  Scenario: Approval publishes r4 and supersedes r3
    Given all six documents of "Spec Pack r4" are generated
    When the tech lead and the product owner each POST /v1/projects/{id}/spec-pack/approve
    Then r4 is "published" and r3 is "superseded"

  @negative
  Scenario: A pack with a failed document cannot be approved
    Given the ADR log is "failed"
    When I approve
    Then the status is 409

  @negative
  Scenario: An engineer cannot approve
    Given I am an "engineer"
    When I approve
    Then the status is 403

  @affected
  Scenario: Approval opens Engineering artifacts
    When r4 is published
    Then the project stage moves to "engineering" and an audit event "spec_pack.approved" exists

  @integration
  Scenario: Approve on the compose stack
    When both roles approve
    Then GET /v1/projects/{id}/spec-pack shows "published"
