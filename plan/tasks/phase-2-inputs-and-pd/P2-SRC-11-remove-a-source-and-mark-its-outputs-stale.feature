# docs: 02-PRD.md § Sources (item 5); 01-OpenAPI-spec.md § Sources (removeSource); 03-Tables-and-fields.md (sources.removed_at, trace_links.stale)
# paths: apps/api/app/routers/sources.py, apps/api/app/services/sources.py, apps/api/tests/unit/sources/test_remove.py, apps/api/tests/integration/test_remove_source.py
# done: How to try it: on the compose stack, call removeSource from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "AC-03: removing a source marks the PD stale". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sources/test_remove.py.
# note: The prototype dialog says "We take its 41 extracted items out of the next generation" and does not list the outputs; the PRD says it lists them. The API returns them. OP-11.
@task:P2-SRC-11 @phase:2 @module:sources @feature:add-sources @area:backend @size:M
@depends:P2-SRC-04,P2-REQ-01,P1-AUDIT-02 @req:SRC-07 @ac:AC-03
@api:removeSource @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Remove a source and mark its outputs stale
  As a product owner
  I want to remove a source after confirmation and see which outputs are now stale
  So that nothing built from a removed source is trusted silently

  @positive
  Scenario: AC-03: removing a source marks the PD stale
    Given the PD r4 was built from "Staffing_policy.docx"
    When I DELETE /v1/sources/{id}
    Then the status is 200 and "SourceRemoved" lists "Product definition r4" as stale
    And its trace links are marked stale

  @negative
  Scenario: A reviewer cannot remove a source
    Given I am a "reviewer"
    When I DELETE a source
    Then the status is 403

  @negative
  Scenario: A source from another workspace is a 404
    When a member of "Acme" DELETEs the id
    Then the status is 404

  @affected
  Scenario: The Overview lists the stale output as an open item
    When the source is removed
    Then GET /v1/projects/{id}/overview has an open item for the stale PD
    And "removed_at" is set so the file leaves the next generation

  @integration
  Scenario: Remove through the real API
    When I remove "Staffing_policy.docx" on the compose stack
    Then retrieval no longer returns its chunks
