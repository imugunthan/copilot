# docs: 02-PRD.md § Sources (item 3), § Acceptance criteria (AC-01); 05-AI-pipeline-product-AI.md § AI features (#2); 03-TDD.md § Background jobs (Extract questions)
# paths: apps/api/app/worker/tasks/extract_questions.py, apps/api/app/pipelines/questions.py, apps/api/app/services/questions.py, apps/api/tests/unit/questions/, apps/api/tests/fixtures/llm/questions/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/questions/ (fake provider, recorded fixtures) and read the output for "AC-01: questions cite the transcript and its time". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-QST-02 @phase:2 @module:questions @feature:answer-open-questions @area:ai @size:M
@depends:P2-QST-01,P2-SRC-10,P2-SKL-02 @req:SRC-05 @ac:AC-01 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Extract open questions from indexed sources with citations
  As a product owner
  I want every indexed source checked for gaps and conflicts, with each question citing the passage that raised it
  So that gaps are closed before the Product Definition is generated

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: AC-01: questions cite the transcript and its time
    Given "Discovery call 03 Dec.vtt" has finished indexing
    When the question extraction job completes
    Then open questions appear with codes like "Q-01"
    And "Q-01" cites "Discovery call 03 Dec" at "14:22"

  @positive
  Scenario: An embedding-similar question is not raised twice
    Given "Q-04" "Which recruitment system receives the escalation request?" is open
    When a new source raises a question with similarity 0.93 to "Q-04"
    Then no new question is created and "Q-04" also cites the new source

  @negative
  Scenario: A failed provider call creates no partial questions
    Given the LLM provider fails on every retry
    When the job runs
    Then the job ends "failed" with the provider error and no questions are added

  @negative
  Scenario: A question without a citation fails the check
    Given the model returns a question with no chunk id
    When the checks run
    Then the model is asked once more and then the job saves nothing for that item

  @affected
  Scenario: The Overview counts the new open questions
    When the job completes with 3 new questions
    Then the project overview lists 3 more open items of kind "question"
