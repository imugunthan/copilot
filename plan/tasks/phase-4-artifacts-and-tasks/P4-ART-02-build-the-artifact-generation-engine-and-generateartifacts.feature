# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts; 01-OpenAPI-spec.md § Artifacts (generateArtifacts); 03-TDD.md § Background jobs (Generate artifacts)
# paths: apps/api/app/routers/artifacts.py, apps/api/app/services/artifact_engine.py, apps/api/tests/unit/artifacts/test_engine.py, apps/api/tests/integration/test_artifacts_generate.py
# done: How to try it: on the compose stack, call generateArtifacts from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Generate returns 202 with one job for all 17". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/artifacts/test_engine.py.
@task:P4-ART-02 @phase:4 @module:artifacts @feature:generate-artifacts @area:backend @size:M
@depends:P4-ART-01,P3-SPEC-05,P1-JOB-03 @req:EA-01 @nfr:NFR-08
@api:generateArtifacts @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Build the artifact generation engine and generateArtifacts
  As a tech lead
  I want to generate all 17 artifacts from the approved Spec Pack in dependency order
  So that engineering gets one consistent set built from Spec Pack r3

  @positive
  Scenario: Generate returns 202 with one job for all 17
    Given "Spec Pack r3" is published
    When I POST /v1/projects/{id}/artifacts/generate
    Then the status is 202 with a job and 17 artifacts queued in dependency order

  @negative
  Scenario: Generate without a published Spec Pack is a 409
    Given the Spec Pack is only a candidate
    When I POST generate
    Then the status is 409

  @negative
  Scenario: An engineer cannot generate
    Given I am an "engineer"
    When I POST generate
    Then the status is 403

  @affected
  Scenario: One failed artifact does not stop the independent ones
    Given "postman" fails its check
    When the job ends
    Then the other 16 are saved and the job reports "postman" failed

  @integration
  Scenario: Generate on the compose stack
    When I generate with the fake provider
    Then 17 artifact versions exist built from "Spec Pack r3"
