# docs: 03-TDD.md § Non-functional targets; 05-AI-pipeline-product-AI.md § Cost and limits
# paths: apps/api/tests/eval/timing.py, docs/runbooks/generation-timing.md
# done: How to try it: run the suite yourself: apps/api/tests/eval/timing.py (journeys: npx playwright test apps/api/tests/eval/timing.py against the compose stack). It must pass for the phase gate.
# note: Run with a real provider on staging; the fake provider gives only a floor (OP-33).
@task:P6-PERF-03 @phase:6 @module:performance @feature:meet-performance-targets @area:test @size:S
@depends:P4-ART-07,P3-SPEC-02 @nfr:NFR-08
@skills:task-bundle-workflow,pytest-cases
Feature: Measure generation time against the targets
  As a tech lead
  I want a run on the golden project that times each Spec Pack document and the full artifact set
  So that a document takes under 3 minutes and the 17 artifacts under 15 minutes

  @positive
  Scenario: Each Spec Pack document is under 3 minutes and the artifact set under 15
    Given the staging stack with a real provider
    When the golden project generates the Spec Pack and the 17 artifacts
    Then each document takes under 3 minutes and the artifacts under 15 minutes in total

  @negative
  Scenario: A slower run is reported with the slowest step
    Given the TDD takes 4 minutes
    When the run ends
    Then the report names "tdd" and the slowest pipeline step

  @affected
  Scenario: Timings are stored for comparison with the last release
    When the run ends
    Then a JSON file is kept as a CI artifact
