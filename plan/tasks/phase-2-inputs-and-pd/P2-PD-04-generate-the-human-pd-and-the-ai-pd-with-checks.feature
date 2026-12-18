# docs: 05-AI-pipeline-product-AI.md § Generation pipeline, § AI features (#4), § Skills and output checks; 02-PRD.md § Product Definition (items 2, 3); ux-screens/dark/04-Product-definition.png
# paths: apps/api/app/worker/tasks/generate_document.py, apps/api/app/pipelines/pd.py, apps/api/tests/unit/pipelines/test_pd.py, apps/api/tests/fixtures/llm/pd/
# done: New LLM fixtures recorded and reviewed
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_pd.py (fake provider, recorded fixtures) and read the output for "Human PD and AI PD are saved as a pair at the same revision". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-PD-04 @phase:2 @module:product-definition @feature:generate-pd @area:ai @size:M
@depends:P2-PD-03,P2-SRC-10,P2-CHAT-05 @req:PD-02 @nfr:NFR-08,NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Generate the Human PD and the AI PD with checks
  As a product owner
  I want a short Human PD and a detailed AI PD generated together from sources, answers and the chat
  So that reviewers read one and agents build from the other, both from the same register

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: Human PD and AI PD are saved as a pair at the same revision
    Given a closed clarification session for "Trackonomy staffing"
    When the generation job completes
    Then "Human PD r5" and "AI PD r5" exist with status "generated", skill "pd-writer v3" and "pd-analyst v2"
    And the Human PD has the sections Vision, Problem, Major capabilities, Representative scenario, Boundaries and Key decisions

  @negative
  Scenario: A failed check re-asks once then saves Failed
    Given the output misses the section "Boundaries" twice
    When the job runs
    Then the version is saved "failed" with the check results and nothing downstream uses it

  @negative
  Scenario: Sections are written with their own retrieval
    When the Problem section is written
    Then retrieval runs for that section and the context stays under 60% of the model window

  @affected
  Scenario: The Overview shows the stage as generated, not approved
    When the job completes
    Then the Overview lists the PD as "In review" and the approval is still open

  @affected
  Scenario: Generation time stays inside the budget on the fake provider
    When the PD job runs on the Trackonomy fixture
    Then the Spec Pack document timing metric is recorded for NFR-08
