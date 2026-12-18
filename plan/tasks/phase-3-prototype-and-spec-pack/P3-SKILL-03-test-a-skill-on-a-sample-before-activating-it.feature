# docs: 01-OpenAPI-spec.md § Skills (testSkill); 10-Screen-summaries.md § 12 · Skills; ux-screens/dark/12-Skills.png
# paths: apps/api/app/routers/skills.py, apps/api/app/services/skill_test.py, apps/api/tests/unit/skills/test_skill_test.py, apps/api/tests/integration/test_skill_test.py
# done: How to try it: run pytest apps/api/app/services/skill_test.py (fake provider, recorded fixtures) and read the output for "A test run returns output and check results without saving a document". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P3-SKILL-03 @phase:3 @module:skills @feature:configure-skills @area:ai @size:M
@depends:P3-SKILL-02,P1-LLM-03 @req:SK-01 @nfr:NFR-09
@api:testSkill @skills:fastapi-endpoint,llm-gateway-call,pytest-cases
Feature: Test a skill on a sample before activating it
  As a workspace admin
  I want to run a skill version on a sample source and see the output and check results
  So that I know a new version works before the team uses it

  Background:
    Given the LLM gateway runs with the fake provider

  @positive
  Scenario: A test run returns output and check results without saving a document
    When I POST /v1/skills/{id}/test with a sample and version 4
    Then the status is 200 with "output" and "checks" and no document version is created

  @negative
  Scenario: A failing check is shown, not hidden
    Given the sample makes the output miss the section "Boundaries"
    When I test
    Then "checks" lists "Boundaries missing" as failed

  @negative
  Scenario: Test runs count against the budget and stop at the cap
    Given the workspace budget is spent
    When I test
    Then the status is 402 with a problem naming the budget

  @affected
  Scenario: The test run is recorded in usage
    When I test a skill
    Then "llm_usage" gains a row with the skill name

  @integration
  Scenario: Test through the real API
    When I test a version on the compose stack
    Then the "SkillTestResult" schema matches
