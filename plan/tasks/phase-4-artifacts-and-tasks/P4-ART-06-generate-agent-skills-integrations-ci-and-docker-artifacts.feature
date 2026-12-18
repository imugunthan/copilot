# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts, § Quality gates; 05-AI-pipeline-product-AI.md § Skills and output checks; engineering-artifacts/08-Skills-for-coding-agents.md, 09, 10, 11
# paths: apps/api/app/pipelines/artifacts/, apps/api/tests/unit/pipelines/artifacts/, apps/api/tests/fixtures/llm/artifacts/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/artifacts/ (fake provider, recorded fixtures) and read the output for "the coding-agent skills, third-party integrations, CI pipeline and Docker setup pass their checks". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-ART-06 @phase:4 @module:artifacts @feature:generate-artifacts @area:ai @size:M
@depends:P4-ART-05 @req:EA-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate agent skills, integrations, CI and Docker artifacts
  As a tech lead
  I want the coding-agent skills, third-party integrations, CI pipeline and Docker setup generated from the Spec Pack with their output checks
  So that the artifacts are valid and agree with each other

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: the coding-agent skills, third-party integrations, CI pipeline and Docker setup pass their checks
    When the generators run
    Then each skill has a name, description and steps and the CI workflow parses as YAML

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given the CI YAML does not parse
    When the job runs
    Then the artifact is saved "failed" with the parser error

  @affected
  Scenario: The output agrees with the other artifacts
    When they are generated
    Then every integration in the TDD has an entry and the Docker services match the environment variables
