# docs: 02-PRD.md § Change requests (item 3); 06-AI-pipeline-engineering-agents.md § Quality gates; 08-Data-hierarchy.md § Versioning
# paths: apps/api/app/worker/tasks/apply_change.py, apps/api/app/services/apply_change.py, apps/api/tests/unit/change_requests/test_apply.py
# done: How to try it: run pytest apps/api/tests/unit/change_requests/test_apply.py (fake provider, recorded fixtures) and read the output for "Approval creates candidate versions and marks the rest impacted". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P5-CR-06 @phase:5 @module:change-requests @feature:change-requests @area:ai @size:M
@depends:P5-CR-05,P3-SPEC-04,P4-TASK-04 @req:CR-03 @ac:AC-13 @nfr:NFR-06
@skills:celery-job,llm-gateway-call,pytest-cases,rls-and-tenancy
Feature: Apply an approved change: new versions and rework flags
  As a tech lead
  I want an approved change to create new document versions and mark affected tasks for rework
  So that the documents and the tasks stay in step with the decision

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: Approval creates candidate versions and marks the rest impacted
    Given "CR-007" is approved and touches "PD-REQ-014" and "PD-REQ-015"
    When the apply job runs
    Then "PD r5" exists as a candidate and the Spec Pack shows "impacted"
    And "TASK-221" and "TASK-231" are marked "rework"

  @negative
  Scenario: A failed apply leaves the old versions in place and the CR still approved
    Given the provider fails
    When the job ends
    Then no new version is saved and the CR shows "apply failed" with Retry

  @negative
  Scenario: Applying twice does not duplicate versions
    When the job runs again for "CR-007"
    Then no second candidate is created

  @affected
  Scenario: Tasks marked rework return to Ready or Blocked by their dependencies
    When "TASK-221" is marked rework
    Then its status follows the task graph
