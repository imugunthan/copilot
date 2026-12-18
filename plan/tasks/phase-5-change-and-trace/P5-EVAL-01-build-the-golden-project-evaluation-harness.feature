# docs: 05-AI-pipeline-product-AI.md § Evaluation; 16-Test-strategy.md § AI evaluation
# paths: apps/api/tests/eval/, apps/api/tests/eval/golden/trackonomy/, apps/api/tests/eval/README.md
# done: How to try it: run the suite yourself: apps/api/tests/eval/ (journeys: npx playwright test apps/api/tests/eval/ against the compose stack). It must pass for the phase gate.
@task:P5-EVAL-01 @phase:5 @module:evaluation @feature:evaluate-ai @area:test @size:M
@depends:P2-PD-05,P3-SPEC-02,P4-TASK-03 @nfr:NFR-09
@skills:pytest-cases,llm-gateway-call,task-bundle-workflow
Feature: Build the golden-project evaluation harness
  As a tech lead
  I want a harness that runs the Trackonomy golden project through the pipelines and scores the output
  So that a prompt or model change is checked before release

  @positive
  Scenario: The harness scores each pipeline on the golden project
    Given the Trackonomy golden inputs and expected registers
    When the harness runs with the fake provider
    Then each pipeline reports a score and the run is stored as JSON

  @negative
  Scenario: A score below the threshold fails the run with the metric
    Given the requirement recall threshold is 0.90 and the score is 0.82
    When the harness runs
    Then it exits non-zero naming "requirement_recall 0.82 < 0.90"

  @affected
  Scenario: The harness runs against recorded fixtures in CI without network
    When CI runs the harness
    Then no provider call is made
