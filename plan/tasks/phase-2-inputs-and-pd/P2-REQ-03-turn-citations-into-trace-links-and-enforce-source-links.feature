# docs: 05-AI-pipeline-product-AI.md § Context and retrieval (Citations), § AI features (#4 checks); 08-Data-hierarchy.md § Trace chain; 03-Tables-and-fields.md (trace_links)
# paths: apps/api/app/pipelines/citations.py, apps/api/app/pipelines/checks/pd_links.py, apps/api/tests/unit/pipelines/test_citations.py
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_citations.py (fake provider, recorded fixtures) and read the output for "Inline [S12] citations become links and leave the visible text". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-REQ-03 @phase:2 @module:requirements @feature:generate-pd @area:ai @size:M
@depends:P2-PD-05,P2-REQ-01 @req:PD-04 @ac:AC-05 @nfr:NFR-06
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Turn citations into trace links and enforce source links
  As a product owner
  I want every inline citation turned into a trace link and a check that every requirement has a source or answer
  So that 100% of requirements are traceable to a passage or chat answer

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: Inline [S12] citations become links and leave the visible text
    Given the model writes "Escalations need sign-off [S12]"
    When the version is saved
    Then a trace link source_chunk "S12" to "PD-REQ-014" exists and the stored text has no "[S12]"

  @negative
  Scenario: A requirement with no source or answer fails the check
    Given "PD-REQ-051" has no citation and no chat answer
    When the checks run
    Then the version is not saved as generated and the check names "PD-REQ-051"

  @negative
  Scenario: A citation of an unknown chunk id is dropped and flagged
    Given the model cites "S999"
    When citations are processed
    Then no link is written and the check result lists it

  @affected
  Scenario: Reasoning sections may be uncited
    Given the skill marks "ADR consequences" as reasoning
    When the check runs on a section with no citation
    Then it passes
