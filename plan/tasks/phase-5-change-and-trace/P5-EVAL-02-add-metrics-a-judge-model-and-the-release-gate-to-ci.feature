# docs: 05-AI-pipeline-product-AI.md § Evaluation; 10-CI-pipeline.md; .github/workflows/
# paths: .github/workflows/eval.yml, apps/api/tests/eval/judge.py, apps/api/tests/eval/thresholds.yml
# done: How to try it: not visible in the app. Run it as described in its paths (.github/workflows/eval.yml) and check the first scenario: "A change to a skill runs the evaluation job"; the CI job or the compose stack shows the result.
# note: Metrics and thresholds are proposals (OP-32).
@task:P5-EVAL-02 @phase:5 @module:evaluation @feature:evaluate-ai @area:infra @size:M
@depends:P5-EVAL-01,P0-CI-04 @nfr:NFR-09
@skills:task-bundle-workflow,pytest-cases
Feature: Add metrics, a judge model and the release gate to CI
  As a tech lead
  I want the evaluation run in CI on pull requests that change prompts, skills or the LLM package
  So that a quality drop blocks the merge

  @positive
  Scenario: A change to a skill runs the evaluation job
    Given a pull request changes "pd-writer" instructions
    When CI starts
    Then the "eval" job runs and posts the scores

  @negative
  Scenario: A drop in score blocks the merge
    Given a metric falls below its threshold
    When the job ends
    Then the status check fails

  @affected
  Scenario: Unrelated changes skip the job
    Given a pull request changes only a README
    When CI starts
    Then the "eval" job is skipped
