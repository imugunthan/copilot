# docs: 06-AI-pipeline-engineering-agents.md § Engineering artifacts, § Quality gates; 05-AI-pipeline-product-AI.md § Skills and output checks; engineering-artifacts/12, 13, 14, 15, 16 in engineering-artifacts/
# paths: apps/api/app/pipelines/artifacts/, apps/api/tests/unit/pipelines/artifacts/, apps/api/tests/fixtures/llm/artifacts/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/artifacts/ (fake provider, recorded fixtures) and read the output for "the package dependency check, router design, state management, authentication and test strategy pass their checks". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P4-ART-07 @phase:4 @module:artifacts @feature:generate-artifacts @area:ai @size:M
@depends:P4-ART-05 @req:EA-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate dependencies, router, state, auth and test strategy
  As a tech lead
  I want the package dependency check, router design, state management, authentication and test strategy generated from the Spec Pack with their output checks
  So that the artifacts are valid and agree with each other

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: the package dependency check, router design, state management, authentication and test strategy pass their checks
    When the generators run
    Then every package lists its licence and every route in the router design matches a screen

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given a package has no licence line
    When the job runs
    Then the check fails and names the package

  @affected
  Scenario: The output agrees with the other artifacts
    When they are generated
    Then the authentication roles match the roles in the Product Definition
