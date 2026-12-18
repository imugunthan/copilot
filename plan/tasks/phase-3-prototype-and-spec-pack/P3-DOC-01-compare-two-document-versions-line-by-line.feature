# docs: 02-PRD.md § Spec Pack (item 5), AC-09; 01-OpenAPI-spec.md § Documents (compareVersions)
# paths: apps/api/app/routers/documents.py, apps/api/app/services/compare.py, apps/api/tests/unit/documents/test_compare.py, apps/api/tests/integration/test_compare.py
# done: How to try it: on the compose stack, call compareVersions from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "AC-09: r4 against base r3 returns added and removed lines". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/documents/test_compare.py.
# note: The prototype compare groups lines by section ("Changed", "Only in r3"); the contract is a line diff. The client groups the lines by heading (OP-20).
@task:P3-DOC-01 @phase:3 @module:documents @feature:compare-versions @area:backend @size:M
@depends:P2-PD-02 @req:SP-05 @ac:AC-09
@api:compareVersions @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Compare two document versions line by line
  As a product owner
  I want to compare two versions of one document
  So that I see exactly what changed between r3 and r4

  @positive
  Scenario: AC-09: r4 against base r3 returns added and removed lines
    Given the PRD has r3 and r4
    When I GET /v1/versions/{r4}/compare?base={r3}
    Then the lines are marked "added", "removed" or "same" with line numbers for both sides

  @negative
  Scenario: Versions of different documents are a 422
    When I compare a PRD version with a TDD version
    Then the status is 422

  @negative
  Scenario: A version of another workspace is a 404
    When a member of "Acme" compares the ids
    Then the status is 404

  @affected
  Scenario: Identical versions return no changes
    When I compare r4 with r4
    Then every line is "same"

  @integration
  Scenario: Compare on the compose stack
    When I compare two generated versions
    Then the "VersionDiff" schema matches
