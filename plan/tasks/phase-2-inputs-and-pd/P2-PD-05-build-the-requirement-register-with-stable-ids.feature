# docs: 05-AI-pipeline-product-AI.md § AI features (#4 register JSON), § Skills and output checks (Structured parts); 08-Data-hierarchy.md § ID conventions; 03-Tables-and-fields.md (requirements)
# paths: apps/api/app/pipelines/register.py, apps/api/app/services/requirements.py, apps/api/tests/unit/pipelines/test_register.py, apps/api/tests/fixtures/llm/register/
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_register.py (fake provider, recorded fixtures) and read the output for "The register parses against its schema and keeps IDs". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-PD-05 @phase:2 @module:product-definition @feature:generate-pd @area:ai @size:M
@depends:P2-PD-04,P2-REQ-01,P2-SKL-02 @req:PD-03 @nfr:NFR-06
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Build the requirement register with stable IDs
  As a product owner
  I want a requirement register parsed from the model output with IDs that stay the same across revisions
  So that PD-REQ-014 means the same requirement in r4 and r5

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: The register parses against its schema and keeps IDs
    Given PD r4 has "PD-REQ-014" "Escalate residual demand to recruitment"
    When r5 is generated with a reworded statement
    Then "PD-REQ-014" keeps its code and a new requirement gets the next free code

  @negative
  Scenario: A requirement with no module or priority fails the check
    Given the model returns a requirement without "priority"
    When the checks run
    Then the run is re-asked once and then saved "failed"

  @negative
  Scenario: IDs are never reused
    Given "PD-REQ-044" was deferred in r4
    When r5 is generated
    Then no new requirement takes "PD-REQ-044"

  @affected
  Scenario: The register counts match the Overview
    When r5 is saved with 98 requirements
    Then the Overview shows 98 and the status split approved, in review, draft, deferred
