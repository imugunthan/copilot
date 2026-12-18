# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts, § Quality gates; 05-AI-pipeline-product-AI.md § Skills and output checks; engineering-artifacts/01-OpenAPI-spec.md, 03-Tables-and-fields.md
# paths: apps/api/app/pipelines/artifacts/, apps/api/tests/unit/pipelines/artifacts/, apps/api/tests/fixtures/llm/artifacts/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/artifacts/ (fake provider, recorded fixtures) and read the output for "the OpenAPI contract and the Tables and fields pass their checks". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-ART-03 @phase:4 @module:artifacts @feature:generate-artifacts @area:ai @size:M
@depends:P4-ART-02 @req:EA-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate the OpenAPI contract and the Tables and fields
  As a tech lead
  I want the OpenAPI contract and the Tables and fields generated from the Spec Pack with their output checks
  So that the artifacts are valid and agree with each other

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: the OpenAPI contract and the Tables and fields pass their checks
    Given "Spec Pack r3" is published
    When the generators run
    Then the OpenAPI document lints clean with Spectral and every table SQL statement parses
    And every operation has an operationId and an error response

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given the OpenAPI output fails Spectral twice
    When the job runs
    Then the artifact is saved "failed" with the Spectral errors

  @affected
  Scenario: The output agrees with the other artifacts
    When both are generated
    Then every table in Tables and fields is used by an operation or marked internal
