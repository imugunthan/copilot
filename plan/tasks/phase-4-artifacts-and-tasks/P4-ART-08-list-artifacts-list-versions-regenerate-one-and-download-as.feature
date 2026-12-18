# docs: 02-PRD.md § Engineering artifacts; 01-OpenAPI-spec.md § Artifacts
# paths: apps/api/app/routers/artifacts.py, apps/api/app/services/artifacts.py, apps/api/tests/unit/artifacts/test_read.py, apps/api/tests/integration/test_artifacts_read.py
# done: How to try it: on the compose stack, call listArtifacts,listArtifactVersions,regenerateArtifact,downloadArtifacts from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The list shows 17 artifacts with status and version". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/artifacts/test_read.py.
@task:P4-ART-08 @phase:4 @module:artifacts @feature:generate-artifacts @area:backend @size:M
@depends:P4-ART-02,P1-PLAT-07 @req:EA-02,EA-03
@api:listArtifacts,listArtifactVersions,regenerateArtifact,downloadArtifacts @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: List artifacts, list versions, regenerate one and download as zip
  As a tech lead
  I want to list artifacts with readiness, open any version, regenerate one keeping its older versions and download all as a zip
  So that I can review, fix one artifact and hand the set to engineering

  @positive
  Scenario: The list shows 17 artifacts with status and version
    When I GET /v1/projects/{id}/artifacts
    Then 17 items return, each with "kind", "status" and "currentVersion"

  @positive
  Scenario: Regenerating one keeps its previous version
    When I POST /v1/artifacts/{id}/regenerate for "openapi"
    Then a job starts and when it ends v2 is current and v1 is still listed

  @positive
  Scenario: Download all returns a zip with a signed URL
    When I GET /v1/projects/{id}/artifacts/download
    Then the status is 200 with a signed URL valid 15 minutes for a zip of 17 files

  @negative
  Scenario: Regenerating while another job runs for it is a 409
    Given "openapi" is generating
    When I POST regenerate
    Then the status is 409

  @negative
  Scenario: An artifact of another workspace is a 404
    When a member of "Acme" lists versions by id
    Then the status is 404

  @affected
  Scenario: Readiness counts feed the Create tasks gate
    When 14 of 17 are ready
    Then the list reports "ready" 14 and names the 3 missing kinds

  @integration
  Scenario: Read and download on the compose stack
    When I list, regenerate and download
    Then the responses match the "Artifact" schemas
