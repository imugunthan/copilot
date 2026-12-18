# docs: 01-OpenAPI-spec.md § Tasks; 02-PRD.md § Tasks; 10-Screen-summaries.md § 08b · Tasks
# paths: apps/api/app/routers/tasks.py, apps/api/app/services/tasks.py, apps/api/tests/unit/tasks/test_read.py, apps/api/tests/integration/test_tasks_read.py
# done: How to try it: on the compose stack, call listTasks,getTask from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Group by module and by feature". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/tasks/test_read.py.
@task:P4-TASK-06 @phase:4 @module:tasks @feature:create-tasks @area:backend @size:M
@depends:P4-TASK-04,P4-TASK-05 @req:TK-01,TK-02
@api:listTasks,getTask @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List tasks and read one task bundle view
  As a tech lead
  I want to list tasks grouped by module or feature and open one with its artifacts, dependencies and tests
  So that I can review a task before it is sent

  @positive
  Scenario: Group by module and by feature
    When I GET /v1/projects/{id}/tasks?group=module and then group=feature
    Then tasks are grouped by module and by feature

  @positive
  Scenario: One task returns artifacts, dependencies, tests and status
    When I GET /v1/tasks/{id} for "TASK-212"
    Then it lists artifacts, "dependsOn" "TASK-211", 3 unit tests and the status

  @negative
  Scenario: An unknown group is a 422
    When I request group=owner
    Then the status is 422

  @negative
  Scenario: A task of another workspace is a 404
    When a member of "Acme" reads the id
    Then the status is 404

  @affected
  Scenario: Counts per status feed the Overview card
    When tasks change status
    Then the Overview "tasks verified" count matches

  @integration
  Scenario: Read on the compose stack
    When I list and open a task
    Then the "Task" schema matches
