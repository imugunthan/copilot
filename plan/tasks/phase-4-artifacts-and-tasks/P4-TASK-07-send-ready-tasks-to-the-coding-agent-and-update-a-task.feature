# docs: 02-PRD.md § Tasks (items 5, 6), AC-12; 01-OpenAPI-spec.md § Tasks (sendTasks, updateTask); 10-Screen-summaries.md § 08b · Tasks
# paths: apps/api/app/routers/tasks.py, apps/api/app/services/task_send.py, apps/api/tests/unit/tasks/test_send.py, apps/api/tests/integration/test_tasks_send.py
# done: How to try it: on the compose stack, call sendTasks,updateTask from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Send moves Ready tasks to With agent and gives pull commands". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/tasks/test_send.py.
@task:P4-TASK-07 @phase:4 @module:tasks @feature:send-tasks-to-agent @area:backend @size:M
@depends:P4-TASK-06,P1-AUDIT-02 @req:TK-05,TK-06 @ac:AC-12
@api:sendTasks,updateTask @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Send ready tasks to the coding agent and update a task
  As a tech lead
  I want to send all Ready tasks to a coding agent with one call and change one task's fields
  So that the agent gets only unblocked tasks

  @positive
  Scenario: Send moves Ready tasks to With agent and gives pull commands
    Given 5 tasks are Ready
    When I POST /v1/projects/{id}/tasks/send
    Then the 5 tasks are "with_agent" and each has a command like "copilot pull r4 --task TASK-211"

  @negative
  Scenario: AC-12: a Blocked task is not sent
    Given "TASK-213" is Blocked by "TASK-212"
    When I POST send
    Then "TASK-213" is not in "TaskSendResult" and its status is unchanged

  @negative
  Scenario: With no Ready tasks the answer is 200 with an empty list
    Given no task is Ready
    When I POST send
    Then "sent" is empty and a message says so

  @negative
  Scenario: An engineer cannot send tasks
    Given I am an "engineer"
    When I POST send
    Then the status is 403

  @affected
  Scenario: Updating a task's priority is audited
    When I PATCH "TASK-211" priority to "high"
    Then an audit event "task.updated" exists

  @integration
  Scenario: Send on the compose stack
    When I send tasks
    Then GET /v1/projects/{id}/tasks shows "with_agent" for them
