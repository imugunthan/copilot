# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts, § Quality gates; 05-AI-pipeline-product-AI.md § Skills and output checks; engineering-artifacts/04-Sample-env.md, 05-Codebase-structure.md, 06-Branching-strategy.md, 07a/07b
# paths: apps/api/app/pipelines/artifacts/, apps/api/tests/unit/pipelines/artifacts/, apps/api/tests/fixtures/llm/artifacts/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/artifacts/ (fake provider, recorded fixtures) and read the output for "the sample environment, codebase structure, branching strategy and best practices pass their checks". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-ART-05 @phase:4 @module:artifacts @feature:generate-artifacts @area:ai @size:M
@depends:P4-ART-03 @req:EA-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate the environment, codebase structure, branching and best practices
  As a tech lead
  I want the sample environment, codebase structure, branching strategy and best practices generated from the Spec Pack with their output checks
  So that the artifacts are valid and agree with each other

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: the sample environment, codebase structure, branching strategy and best practices pass their checks
    When the generators run
    Then every environment variable has a default or "required" and the structure lists both apps and the packages

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given the structure document misses "packages/llm"
    When the job runs
    Then the check fails and the model is asked once more

  @affected
  Scenario: The output agrees with the other artifacts
    When they are generated
    Then every variable named in the TDD is in the sample environment
