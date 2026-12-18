# docs: 06-AI-pipeline-engineering-agents.md § Task bundle; 02-PRD.md § Tasks (items 1, 2); 08-Data-hierarchy.md § Trace chain
# paths: apps/api/app/pipelines/tasks.py, apps/api/tests/unit/pipelines/test_tasks.py, apps/api/tests/fixtures/llm/tasks/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_tasks.py (fake provider, recorded fixtures) and read the output for "A task lists its artifacts, dependencies and affected modules". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-TASK-03 @phase:4 @module:tasks @feature:create-tasks @area:ai @size:M
@depends:P4-TASK-02 @req:TK-01,TK-02 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Write tasks with artifacts, dependencies and affected modules
  As a tech lead
  I want tasks that list the artifacts they build on, their dependencies and the modules they affect
  So that an agent has everything it needs for one task

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: A task lists its artifacts, dependencies and affected modules
    Given the Trackonomy 17 artifacts
    When tasks are generated
    Then "TASK-212" lists artifacts "openapi" and "tables", depends on "TASK-211" and affects "Recruitment escalation" and "Notifications"

  @negative
  Scenario: A task with no artifact reference fails the check
    Given the model returns a task with no artifacts
    When the checks run
    Then the model is asked once more and then the task is dropped with a note

  @affected
  Scenario: Each requirement is linked to at least one task
    When generation ends
    Then trace links from "PD-REQ-014" to its tasks exist
