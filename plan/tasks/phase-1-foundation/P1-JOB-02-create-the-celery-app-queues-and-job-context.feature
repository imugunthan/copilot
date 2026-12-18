# docs: 03-TDD.md § Background jobs; celery-job SKILL; 05-Codebase-structure.md § Backend (worker/)
# paths: apps/api/app/worker/celery_app.py, apps/api/app/worker/context.py, apps/api/app/services/jobs.py, apps/api/tests/unit/worker/
# done: How to try it: run pytest apps/api/tests/unit/worker/ (fake provider, recorded fixtures) and read the output for "A job runs under the right workspace and reports progress". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: No API operation here; the job read endpoints are P1-JOB-03.
@task:P1-JOB-02 @phase:1 @module:jobs @feature:platform @area:ai @size:M
@depends:P1-JOB-01,P1-PLAT-02,P0-DEV-01 @nfr:NFR-09
@skills:celery-job,rls-and-tenancy,pytest-cases
Feature: Create the Celery app, queues and job_context
  As an engineer
  I want five queues, a beat schedule and a job_context that sets the workspace, tracks progress and retries transient errors
  So that every later long task follows one pattern and survives restarts

  @positive
  Scenario: A job runs under the right workspace and reports progress
    Given a queued job for workspace "Reckonsys"
    When the task runs inside job_context
    Then "app.workspace_id" is set to "Reckonsys" on its session
    And "job.progress(40, 'Generating TDD, section 3 of 7')" writes the row and publishes to Redis

  @negative
  Scenario: A transient error retries with backoff up to 3 times
    Given the step raises a provider timeout
    When the task runs
    Then it retries 3 times with exponential backoff
    And the job ends "failed" with the error after the last retry

  @negative
  Scenario: A validation failure does not retry
    Given the step raises a validation error
    When the task runs
    Then the job ends "failed" after one attempt

  @affected
  Scenario: A job never marks its output ready until checks pass
    Given a step finishes with one failed check
    When job.succeed is called
    Then the call is refused and the job stays "failed" with the check results
