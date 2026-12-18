# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts, § Quality gates; 05-AI-pipeline-product-AI.md § Skills and output checks; engineering-artifacts/02-ERD.md, 17-Postman-collection.md
# paths: apps/api/app/pipelines/artifacts/, apps/api/tests/unit/pipelines/artifacts/, apps/api/tests/fixtures/llm/artifacts/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/artifacts/ (fake provider, recorded fixtures) and read the output for "the ERD and the Postman collection pass their checks". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-ART-04 @phase:4 @module:artifacts @feature:generate-artifacts @area:ai @size:M
@depends:P4-ART-03 @req:EA-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate the ERD and the Postman collection
  As a tech lead
  I want the ERD and the Postman collection generated from the Spec Pack with their output checks
  So that the artifacts are valid and agree with each other

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: the ERD and the Postman collection pass their checks
    Given the OpenAPI and Tables are ready
    When the generators run
    Then the ERD parses as Mermaid and the Postman collection has one request per operation

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given the ERD does not parse
    When the job runs
    Then the artifact is saved "failed" with the parser error

  @affected
  Scenario: The output agrees with the other artifacts
    When both are generated
    Then every ERD table is in Tables and fields and every request path is in the OpenAPI
