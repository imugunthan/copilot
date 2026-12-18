# docs: 06-AI-pipeline-engineering-agents.md § Task bundle; 01-OpenAPI-spec.md § Agent (pullTaskBundle)
# paths: apps/api/app/routers/agent.py, apps/api/app/services/task_bundle.py, apps/api/tests/unit/agent/test_bundle.py, apps/api/tests/integration/test_bundle.py
# done: How to try it: on the compose stack, call pullTaskBundle from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The bundle has the task, artifacts, skills and tests". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/agent/test_bundle.py.
@task:P4-AGENT-04 @phase:4 @module:agent @feature:run-coding-agent @area:backend @size:M
@depends:P4-AGENT-03,P4-TASK-07 @req:TK-06
@api:pullTaskBundle @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Pull a task bundle
  As a coding agent
  I want one call that returns the task, its artifact files, relevant skills and test files
  So that I can build the task test-first with everything in hand

  @positive
  Scenario: The bundle has the task, artifacts, skills and tests
    Given "TASK-211" is "with_agent"
    When I GET /v1/agent/tasks/TASK-211/bundle with revision "r4"
    Then the bundle has the Gherkin story, the artifact files it builds on, the skills and the test list

  @negative
  Scenario: A Blocked task has no bundle (409)
    Given "TASK-213" is Blocked
    When I pull its bundle
    Then the status is 409

  @negative
  Scenario: An unknown revision is a 404
    When I pull with revision "r9"
    Then the status is 404

  @affected
  Scenario: Repository files are left out when the workspace disallows agent reads
    Given "Let coding agents read the repository" is off
    When I pull a bundle
    Then no repository chunk is included

  @integration
  Scenario: Pull on the compose stack
    When I pull a bundle with a token
    Then it matches the "TaskBundle" schema
