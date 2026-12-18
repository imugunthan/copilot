# docs: 05-AI-pipeline-product-AI.md § Cost and limits; 03-TDD.md § Background jobs
# paths: apps/api/app/services/budget.py, apps/api/tests/unit/usage/test_budget.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/usage/test_budget.py and read the first scenario: "80% sends one alert and the call goes on". Its effect shows in the tasks that build on it.
@task:P5-USAGE-02 @phase:5 @module:usage @feature:track-usage @area:backend @size:S
@depends:P5-USAGE-01 @req:LLM-03 @nfr:NFR-09
@skills:celery-job,pytest-cases,rls-and-tenancy
Feature: Alert at 80% and 100% of the workspace budget
  As a workspace admin
  I want an alert at 80% of the monthly budget and a stop at 100%
  So that generation does not run past the budget without my knowing

  @positive
  Scenario: 80% sends one alert and the call goes on
    Given a budget of 500 and usage of 401
    When a call is made
    Then one alert is sent and the call runs

  @negative
  Scenario: 100% refuses new calls with a 402 problem
    Given usage is 500 of 500
    When a generation is requested
    Then the status is 402 with "Budget spent"

  @affected
  Scenario: Alerts are not repeated within the month
    When usage stays above 80%
    Then no second alert is sent
