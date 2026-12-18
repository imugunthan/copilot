# docs: 02-PRD.md § Tasks (items 3, 4), AC-11; 16-Test-strategy.md; 06-AI-pipeline-engineering-agents.md § Quality gates
# paths: apps/api/app/pipelines/task_tests.py, apps/api/tests/unit/pipelines/test_task_tests.py, apps/api/tests/fixtures/llm/task_tests/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/app/pipelines/task_tests.py (fake provider, recorded fixtures) and read the output for "AC-11: an API task has one positive, one negative and one affected unit test". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-TASK-05 @phase:4 @module:tasks @feature:create-tasks @area:ai @size:M
@depends:P4-TASK-03 @req:TK-03,TK-04 @ac:AC-11 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate unit and integration tests for every task
  As a tech lead
  I want each task to carry positive, negative and affected-flow unit tests and integration tests for its APIs
  So that an agent builds test-first and the integration tests run once the APIs are connected

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: AC-11: an API task has one positive, one negative and one affected unit test
    Given "TASK-211" builds an API
    When it is opened
    Then it has at least one positive, one negative and one affected-flow unit test, and an integration test

  @negative
  Scenario: A task with no negative test fails the check
    Given the model returns only positive tests
    When the checks run
    Then it is asked once more and then saved with a "missing negative" flag

  @affected
  Scenario: Integration tests run only after their APIs are linked
    When a task's APIs are not yet implemented
    Then its integration tests are marked "waits for TASK-211"
