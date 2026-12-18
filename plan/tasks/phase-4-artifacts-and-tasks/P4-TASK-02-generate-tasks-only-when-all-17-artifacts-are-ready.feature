# docs: 02-PRD.md § Tasks; 01-OpenAPI-spec.md § Tasks (generateTasks); 06-AI-pipeline-engineering-agents.md § Task bundle
# paths: apps/api/app/routers/tasks.py, apps/api/app/services/task_generate.py, apps/api/tests/unit/tasks/test_generate.py, apps/api/tests/integration/test_tasks_generate.py
# done: How to try it: on the compose stack, call generateTasks from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "All 17 ready returns 202 and a job". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/tasks/test_generate.py.
@task:P4-TASK-02 @phase:4 @module:tasks @feature:create-tasks @area:backend @size:M
@depends:P4-TASK-01,P4-ART-08 @req:EA-04,TK-01 @ac:AC-10 @nfr:NFR-08
@api:generateTasks @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Generate tasks only when all 17 artifacts are ready
  As a tech lead
  I want to create tasks by module and feature once all 17 artifacts are ready
  So that no task is written against an incomplete set

  @positive
  Scenario: All 17 ready returns 202 and a job
    Given all 17 artifacts are ready
    When I POST /v1/projects/{id}/tasks/generate
    Then the status is 202 with a job of kind "generate_tasks"

  @negative
  Scenario: AC-10: 14 of 17 ready is a 409 naming the 3
    Given 14 of 17 artifacts are ready
    When I POST generate
    Then the status is 409 and "errors[]" names the 3 missing artifacts

  @negative
  Scenario: An engineer cannot generate tasks
    Given I am an "engineer"
    When I POST generate
    Then the status is 403

  @affected
  Scenario: Each task is by module and by feature including related modules
    When generation ends
    Then every task has one module, one feature and a list of affected modules

  @integration
  Scenario: Generate on the compose stack
    When I generate with the fake provider
    Then GET /v1/projects/{id}/tasks lists tasks
