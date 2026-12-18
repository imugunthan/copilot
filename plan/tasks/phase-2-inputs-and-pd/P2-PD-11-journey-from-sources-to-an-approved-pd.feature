# docs: 16-Test-strategy.md § End-to-end journeys (Sources to PD); playwright-e2e SKILL; 09-Screen-flow-and-navigation.md § Journeys by role
# paths: apps/web/e2e/sources-to-pd.spec.ts, apps/web/e2e/fixtures/
# done: How to try it: run the suite yourself: apps/web/e2e/sources-to-pd.spec.ts (journeys: npx playwright test apps/web/e2e/sources-to-pd.spec.ts against the compose stack). It must pass for the phase gate.
# note: Runs on the seeded Trackonomy staffing project with the fake LLM provider; assert structure, not wording.
@task:P2-PD-11 @phase:2 @module:product-definition @feature:generate-pd @area:test @size:M
@depends:P2-PD-10,P2-QST-06,P2-OVW-02,P2-REQ-04 @req:PD-04 @ac:AC-05 @nfr:NFR-11
@skills:playwright-e2e,task-bundle-workflow
Feature: Journey: from sources to an approved PD
  As a product owner
  I want the full path from Projects to an exported PD run in a browser
  So that gate G2 proves sources, questions, chat, generation, approval and export work together

  @positive @e2e
  Scenario: Projects to Sources to chat to PD to export
    Given I am signed in as the product owner on the compose stack with the seeded sources
    When I open "Trackonomy staffing", answer 5 of 7 questions and defer 2, generate the PD, approve it and export one file per capability as DOCX
    Then each requirement I open shows at least one source passage or chat answer
    And a zip of DOCX files downloads

  @negative
  Scenario: Generate is not offered before sources are Ready
    Given a source is still Indexing
    When I look at "Generate product definition"
    Then it is disabled and names the source that is not ready

  @affected
  Scenario: Removing a source shows Stale and an Overview item
    When I remove "Staffing_policy.docx" after approval
    Then the PD shows "Stale" and the Overview lists it

  @a11y
  Scenario: Every visited screen passes axe
    When axe runs on Projects, Overview, Sources and Product definition
    Then there are no serious or critical violations
