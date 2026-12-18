# docs: 01-OpenAPI-spec.md § Spec Pack (generateSpecPack); 03-TDD.md § Background jobs; 02-PRD.md § Spec Pack (item 3)
# paths: apps/api/app/routers/spec_pack.py, apps/api/app/services/spec_pack_generate.py, apps/api/tests/unit/spec_pack/test_generate.py, apps/api/tests/integration/test_spec_pack_generate.py
# done: How to try it: on the compose stack, call generateSpecPack from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Generate creates candidate revision r4 and a job". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/spec_pack/test_generate.py.
@task:P3-SPEC-04 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:backend @size:M
@depends:P3-SPEC-03,P3-SPEC-02,P3-DEC-04 @req:SP-01 @nfr:NFR-08
@api:generateSpecPack @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Start Spec Pack generation and read its jobs
  As a tech lead
  I want to generate the Spec Pack for the approved PD in one call
  So that all six documents are built in order with one job to follow

  @positive
  Scenario: Generate creates candidate revision r4 and a job
    Given PD r4 is approved and every session is closed
    When I POST /v1/projects/{id}/spec-pack/generate
    Then the status is 202 with a job and a candidate "Spec Pack r4"

  @negative
  Scenario: Generate without an approved PD is a 409
    Given PD r5 is only in review
    When I POST generate
    Then the status is 409

  @negative
  Scenario: A reviewer cannot generate
    Given I am a "reviewer"
    When I POST generate
    Then the status is 403

  @affected
  Scenario: Documents unchanged by the decisions are reused as the same version
    Given only the TDD changed
    When r4 is generated
    Then the other five documents are not regenerated

  @integration
  Scenario: Generate on the compose stack
    When I generate and follow the job
    Then six document versions exist for "r4"
