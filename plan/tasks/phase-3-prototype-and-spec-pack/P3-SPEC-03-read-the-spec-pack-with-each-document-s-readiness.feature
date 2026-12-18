# docs: 02-PRD.md § Spec Pack; 01-OpenAPI-spec.md § Spec Pack (getSpecPack); 10-Screen-summaries.md § 07 · Spec Pack
# paths: apps/api/app/routers/spec_pack.py, apps/api/app/services/spec_pack.py, apps/api/tests/unit/spec_pack/test_read.py, apps/api/tests/integration/test_spec_pack_read.py
# done: How to try it: on the compose stack, call getSpecPack from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The pack lists six documents with status and blocking decisions". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/spec_pack/test_read.py.
@task:P3-SPEC-03 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:backend @size:M
@depends:P3-SPEC-01,P3-DEC-03 @req:SP-06
@api:getSpecPack @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read the Spec Pack with each document's readiness
  As a tech lead
  I want one call that returns the six documents with status, open decisions and the manifest
  So that the Spec Pack screen shows what is ready, blocked or stale

  @positive
  Scenario: The pack lists six documents with status and blocking decisions
    When I GET /v1/projects/{id}/spec-pack
    Then "documents" has PRD, TDD, ADR log, Product AI pipeline, Agent pipeline and UX references
    And each has "status" and its open decision count

  @positive
  Scenario: The manifest lists versions, skills and models
    Then "manifest" lists each version with its skill version and model

  @negative
  Scenario: A project of another workspace is a 404
    When a member of "Acme" requests the pack
    Then the status is 404

  @affected
  Scenario: Impacted documents show why
    Given CR-007 is approved
    When I GET the pack
    Then "PRD" shows "impacted" with the reason "CR-007"

  @integration
  Scenario: Read the pack on the compose stack
    When I read the pack after seeding
    Then the "SpecPack" schema matches
