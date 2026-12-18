# docs: 02-PRD.md § Projects and Overview (item 3); 01-OpenAPI-spec.md § Projects (getOverview); 07a-Best-practices-backend.md § Data access (query-count test); 10-Screen-summaries.md § 02 · Overview
# paths: apps/api/app/routers/projects.py, apps/api/app/services/overview.py, apps/api/tests/unit/projects/test_overview.py, apps/api/tests/integration/test_overview.py
# done: How to try it: on the compose stack, call getOverview from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The overview returns six stages with a status". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/projects/test_overview.py.
@task:P2-OVW-01 @phase:2 @module:overview @feature:manage-projects @area:backend @size:M
@depends:P2-QST-04,P2-PD-06,P2-SRC-11 @req:SRC-07 @ac:AC-03 @nfr:NFR-07
@api:getOverview @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Aggregate the project overview: stages, open items and activity
  As a product owner
  I want one call that returns stage progress, requirement counts, open items and recent activity
  So that the Overview and the sidebar badges load fast from one query

  @positive
  Scenario: The overview returns six stages with a status
    When I GET /v1/projects/{id}/overview for "Trackonomy staffing"
    Then "stages" has Sources done, Product definition in review, UX review impacted, Spec Pack impacted, Engineering in progress, Validation not started

  @positive
  Scenario: AC-03: a stale PD is listed as an open item
    Given the source "Staffing_policy.docx" was removed
    When I GET the overview
    Then "openItems" has a "review" item for the stale PD

  @negative
  Scenario: A project of another workspace is a 404
    When a member of "Acme" requests the overview
    Then the status is 404

  @affected
  Scenario: Requirement counts split approved, in review, draft and deferred
    Given 98 requirements: 86 approved, 8 in review, 3 draft, 1 deferred
    When I GET the overview
    Then "requirements" reports those counts and total 98

  @affected
  Scenario: The overview issues at most 6 queries
    When the overview endpoint runs with the query counter
    Then assert_max_queries(6) passes

  @integration
  Scenario: Overview on the compose stack
    When I open the overview after seeding
    Then the body matches the "Overview" schema
