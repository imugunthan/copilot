# docs: 02-PRD.md § Sources (items 2, 3); 01-OpenAPI-spec.md § Sources; 03-TDD.md § Background jobs (Index source)
# paths: apps/api/app/routers/sources.py, apps/api/app/services/sources.py, apps/api/app/schemas/sources.py, apps/api/tests/unit/sources/, apps/api/tests/integration/test_sources.py
# done: How to try it: on the compose stack, call addSource,listSources,getSource from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Registering an upload returns 202 and starts indexing". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sources/.
@task:P2-SRC-04 @phase:2 @module:sources @feature:add-sources @area:backend @size:M
@depends:P2-SRC-03,P1-AUDIT-02 @req:SRC-01,SRC-02,SRC-03,SRC-04
@api:addSource,listSources,getSource @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Register, list and read sources and start indexing
  As a product owner
  I want to register an uploaded file or link a read-only repository and watch it go from Queued to Ready
  So that each input has a visible index status and starts indexing on its own

  @positive
  Scenario: Registering an upload returns 202 and starts indexing
    When I POST /v1/projects/{id}/sources with the upload ticket for "Discovery call 03 Dec.vtt" and kind "transcript"
    Then the status is 202 with a "SourceAccepted" and its job id
    And the source status is "queued"

  @positive
  Scenario: Linking a repository records branch and url
    When I POST a source of kind "repository" with "https://github.com/trackonomy/platform" and branch "main"
    Then the source is created and its status moves to "indexing"

  @negative
  Scenario: Only product owner and tech lead can add sources
    Given I am an "engineer"
    When I POST a source
    Then the status is 403

  @negative
  Scenario: The same file registered twice is a 409
    Given "Staffing_policy.docx" is already registered
    When I register the same ticket again
    Then the status is 409

  @affected
  Scenario: The Sources count shown on the Overview is the live count
    When a source is added and one is removed
    Then GET /v1/projects/{id}/sources and the Overview agree on the count

  @integration
  Scenario: Register and watch the job
    When I register a file and follow GET /v1/jobs/{jobId}/stream on the compose stack
    Then the source ends "ready" with "itemsExtracted" greater than 0
