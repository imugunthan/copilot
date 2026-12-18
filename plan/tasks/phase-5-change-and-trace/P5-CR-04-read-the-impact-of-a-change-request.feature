# docs: 01-OpenAPI-spec.md § Change requests (getImpact); 02-PRD.md AC-13
# paths: apps/api/app/routers/change_requests.py, apps/api/app/services/impact_read.py, apps/api/tests/unit/change_requests/test_impact_read.py, apps/api/tests/integration/test_impact.py
# done: How to try it: on the compose stack, call getImpact from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "AC-13: the impact groups tables, APIs, tasks and tests". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/change_requests/test_impact_read.py.
@task:P5-CR-04 @phase:5 @module:change-requests @feature:change-requests @area:backend @size:S
@depends:P5-CR-03 @req:CR-02 @ac:AC-13
@api:getImpact @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read the impact of a change request
  As a tech lead
  I want to read the impact of a change request grouped by item type
  So that the CR screen shows it before I approve

  @positive
  Scenario: AC-13: the impact groups tables, APIs, tasks and tests
    When I GET /v1/change-requests/{id}/impact for "CR-007"
    Then the body groups "tables", "apis", "tasks" and "tests" with codes such as "TASK-221"

  @negative
  Scenario: A CR still being analysed returns 202 with the job
    Given the impact job is running
    When I GET the impact
    Then the status is 202

  @negative
  Scenario: A CR of another workspace is a 404
    When a member of "Acme" reads the id
    Then the status is 404

  @affected
  Scenario: Counts match the CR list badges
    When I read the impact
    Then the totals equal the counts on the list

  @integration
  Scenario: Read on the compose stack
    When I read an impact after analysis
    Then the "Impact" schema matches
