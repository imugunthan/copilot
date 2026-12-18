# docs: 16-Test-strategy.md § End-to-end journeys (Spec Pack session); playwright-e2e SKILL
# paths: apps/web/e2e/spec-pack-session.spec.ts
# done: How to try it: run the suite yourself: apps/web/e2e/spec-pack-session.spec.ts (journeys: npx playwright test apps/web/e2e/spec-pack-session.spec.ts against the compose stack). It must pass for the phase gate.
@task:P3-SPEC-07 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:test @size:M
@depends:P3-SPEC-06,P3-DEC-05,P3-DOC-03,P3-UX-06,P3-SPEC-05 @req:SP-03 @ac:AC-08 @nfr:NFR-10
@skills:playwright-e2e,task-bundle-workflow
Feature: Journey: Spec Pack session to an approved revision
  As a tech lead
  I want the Spec Pack path run in a browser from the prototype to a published revision
  So that gate G3 proves sessions, generation, compare and approval work together

  @positive @e2e
  Scenario: Prototype to session to generate to compare to approve
    Given the seeded project with PD r4 approved
    When I add the prototype, open the TDD session, decide "D-004" and "D-005", close it, generate the Spec Pack and approve r4
    Then "Spec Pack r4" is published and comparing r4 with r3 shows added and removed lines

  @negative
  Scenario: Generate is blocked until the decisions are made
    Given "D-004" is open
    When I look at the TDD card
    Then Generate is disabled

  @affected
  Scenario: A prototype upload cannot read the app cookies
    When I upload the cookie-probing HTML
    Then the probe reports no cookies and the API call fails

  @a11y
  Scenario: Spec Pack and UX Prototype pass axe
    When axe runs
    Then there are no serious violations
