# docs: 05-AI-pipeline-product-AI.md § AI features (#6 Spec Pack decision session); 02-PRD.md § Spec Pack (items 1, 2); ux-screens/states/07a-*.png
# paths: apps/api/app/pipelines/decision_session.py, apps/api/tests/unit/pipelines/test_decision_session.py, apps/api/tests/fixtures/llm/decisions/
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_decision_session.py (fake provider, recorded fixtures) and read the output for "The TDD session raises decisions with options and a recommendation". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P3-DEC-02 @phase:3 @module:decisions @feature:spec-pack-sessions @area:ai @size:M
@depends:P3-DEC-01,P2-CHAT-05,P3-SKILL-04 @req:SP-01 @ac:AC-08 @nfr:NFR-09
@skills:llm-gateway-call,celery-job,pytest-cases
Feature: Run a decision session per Spec Pack document
  As a tech lead
  I want the assistant to raise decisions with options and a recommendation for one document at a time
  So that each document's open questions are decided before it is generated

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: The TDD session raises decisions with options and a recommendation
    Given PD r4 and the prototype are approved
    When the "tdd" session opens
    Then the assistant lists decisions such as "D-004 · Which queue runs the jobs?" with 2 to 4 options and a recommendation with a reason

  @positive
  Scenario: A chosen option is recorded with reason and owner
    When I choose "Celery and Redis" and say "Already in the stack"
    Then "D-004" is decided with that reason and owner "tech lead"

  @negative
  Scenario: A decision without options is not saved
    Given the model returns a decision with no options
    When the checks run
    Then it is asked once more and then dropped with a note

  @affected
  Scenario: Blocking decisions are counted for the generate gate
    When 2 decisions are marked blocking and unresolved
    Then the session reports "2 open blocking decisions"
