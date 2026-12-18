# docs: 05-AI-pipeline-product-AI.md § AI features (#8 Impact analysis); 02-PRD.md § Change requests (item 2), AC-13; 08-Data-hierarchy.md § Trace chain
# paths: apps/api/app/worker/tasks/impact.py, apps/api/app/pipelines/impact.py, apps/api/tests/unit/pipelines/test_impact.py, apps/api/tests/fixtures/llm/impact/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_impact.py (fake provider, recorded fixtures) and read the output for "AC-13: a CR on the TDD data model lists tables, APIs, tasks and tests". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: Impact-analyst skill is seeded in this task (not in P2-SKL-02 or P3-SKILL-04).
@task:P5-CR-03 @phase:5 @module:change-requests @feature:change-requests @area:ai @size:M
@depends:P5-CR-02,P4-TASK-06,P2-REQ-03 @req:CR-02 @ac:AC-13 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Analyse the impact of a change request
  As a tech lead
  I want the impact of a change request on documents, artifacts, tasks and tests worked out before approval
  So that I know the effect before I decide

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: AC-13: a CR on the TDD data model lists tables, APIs, tasks and tests
    Given an approved TDD
    When "CR-007" targets its data model section
    Then the impact lists affected tables, APIs, tasks and tests using trace links first and the model second

  @negative
  Scenario: A CR with no trace links says so and does not invent impact
    Given the target section has no trace links
    When the impact runs
    Then the impact is empty with "No linked items found" and the CR is flagged for manual review

  @affected
  Scenario: Impact rows are stored for the CR screen
    When the job ends
    Then "cr_impacts" has a row per item with its type and code
