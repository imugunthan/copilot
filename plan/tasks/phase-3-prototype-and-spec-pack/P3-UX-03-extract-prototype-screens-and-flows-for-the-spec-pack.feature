# docs: 05-AI-pipeline-product-AI.md § AI features (#5 UX reference input); 02-PRD.md § UX Prototype (item 5); 07-UX-references.md § The 13 screens
# paths: apps/api/app/pipelines/prototype_extract.py, apps/api/tests/unit/pipelines/test_prototype_extract.py, apps/api/tests/fixtures/prototypes/
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_prototype_extract.py (fake provider, recorded fixtures) and read the output for "The extraction lists screens with routes and linked requirements". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P3-UX-03 @phase:3 @module:prototype @feature:review-prototype @area:ai @size:M
@depends:P3-UX-02,P1-LLM-03 @req:UX-05 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Extract prototype screens and flows for the Spec Pack
  As a tech lead
  I want the screens, flows and components of the prototype listed as structured data
  So that the Spec Pack uses the prototype's screens and flows as input

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: The extraction lists screens with routes and linked requirements
    Given the uploaded prototype with 13 screens
    When extraction runs
    Then "screens" has 13 entries with a name and route such as "Sources" and "/sources"
    And flows list the steps, for example "Sources > Product definition > Spec Pack"

  @negative
  Scenario: A prototype with no readable screens is marked Failed with a reason
    Given the HTML has no screen markers
    When extraction runs
    Then the prototype is "failed" with "No screens found" and the Spec Pack is not blocked

  @negative
  Scenario: Scripts in the file are never run by the extractor
    Given the HTML has an inline script that calls fetch
    When extraction runs
    Then no network call is made

  @affected
  Scenario: The Spec Pack context includes the extracted screens
    When a Spec Pack document is generated
    Then the prompt context lists the extracted screens and flows
