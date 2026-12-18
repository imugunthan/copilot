# docs: 06-AI-pipeline-engineering-agents.md § Quality gates; 01-OpenAPI-spec.md § Agent (reportTaskStatus)
# paths: apps/api/app/routers/agent.py, apps/api/app/services/task_report.py, apps/api/tests/unit/agent/test_report.py, apps/api/tests/integration/test_report.py
# done: How to try it: on the compose stack, call reportTaskStatus from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Reporting implemented unblocks dependents". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/agent/test_report.py.
@task:P4-AGENT-05 @phase:4 @module:agent @feature:run-coding-agent @area:backend @size:M
@depends:P4-AGENT-04,P4-TASK-04 @req:TK-05 @ac:AC-12
@api:reportTaskStatus @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Receive task status reports from the agent
  As a coding agent
  I want to report Implemented with the PR link and test results
  So that the task status and the Blocked tasks behind it update at once

  @positive
  Scenario: Reporting implemented unblocks dependents
    Given "TASK-213" depends on "TASK-212"
    When the agent reports "TASK-212" "implemented" with a PR url and tests 12 passed 0 failed
    Then "TASK-213" becomes "ready"

  @negative
  Scenario: A report with failing tests cannot be Implemented
    When the agent reports "implemented" with 2 failed tests
    Then the status is 422

  @negative
  Scenario: A report for a task not with the agent is a 409
    Given "TASK-221" is "ready"
    When the agent reports on it
    Then the status is 409

  @affected
  Scenario: Done is set only by a person
    When the agent reports "implemented"
    Then the status is "implemented", not "done"

  @integration
  Scenario: Report on the compose stack
    When the agent reports
    Then GET /v1/projects/{id}/tasks shows the new status
