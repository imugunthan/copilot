# docs: 05-AI-pipeline-product-AI.md § Generation pipeline, § AI features (#7); 02-PRD.md § Spec Pack (item 3)
# paths: apps/api/app/pipelines/spec_pack_docs.py, apps/api/app/worker/tasks/generate_spec_doc.py, apps/api/tests/unit/pipelines/test_spec_docs.py, apps/api/tests/fixtures/llm/specpack/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_spec_docs.py (fake provider, recorded fixtures) and read the output for "The TDD is written from decisions with every requirement referenced". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P3-SPEC-02 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:ai @size:M
@depends:P3-SPEC-01,P3-DEC-02,P2-SRC-10 @req:SP-01 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate one Spec Pack document with checks
  As a tech lead
  I want each of the six documents generated from the approved PD, the decisions, the prototype and the code
  So that the Spec Pack is consistent and every requirement is referenced

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: The TDD is written from decisions with every requirement referenced
    Given PD r4 is approved and "D-004" and "D-005" are decided
    When the TDD job completes
    Then the TDD version is saved "generated" with skill "tdd-writer v2"
    And every Must requirement id appears in it

  @negative
  Scenario: A missing requirement fails the check and re-asks once
    Given the output omits "PD-REQ-014"
    When the checks run
    Then the model is asked once more and then the version is saved "failed" naming "PD-REQ-014"

  @negative
  Scenario: A job over the time budget is marked slow, not failed
    Given a document takes 4 minutes
    When it ends
    Then the metric "spec_doc_seconds" is above the 3 minute target and a warning is logged

  @affected
  Scenario: The manifest records the skill and model used
    When the document is saved
    Then the manifest lists the skill version, model and prompt hash
