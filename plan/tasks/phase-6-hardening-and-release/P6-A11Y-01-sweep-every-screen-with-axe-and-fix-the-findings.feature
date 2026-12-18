# docs: 07-UX-references.md § Accessibility; 07b-Best-practices-frontend.md § Accessibility; 16-Test-strategy.md
# paths: apps/web/e2e/a11y.spec.ts
# done: How to try it: run the suite yourself: apps/web/e2e/a11y.spec.ts (journeys: npx playwright test apps/web/e2e/a11y.spec.ts against the compose stack). It must pass for the phase gate.
@task:P6-A11Y-01 @phase:6 @module:accessibility @feature:meet-accessibility @area:test @size:M
@depends:P5-TRACE-03,P5-CR-09,P4-TASK-10,P3-SKILL-06,P5-USAGE-03 @nfr:NFR-11
@skills:playwright-e2e,vitest-rtl-cases
Feature: Sweep every screen with axe and fix the findings
  As a product owner
  I want all 13 screens and their dialogs checked with axe in dark and light
  So that the product meets WCAG 2.2 AA

  @positive
  Scenario: No serious or critical violation on any screen in either theme
    When axe runs on 13 screens and their dialogs in dark and light
    Then there are no serious or critical violations

  @negative
  Scenario: A new violation fails CI with the rule and the element
    Given a button without a name
    When the sweep runs
    Then CI fails naming "button-name" and the selector

  @affected
  Scenario: Contrast of every status tag passes 4.5:1
    When the contrast check runs on all status tags
    Then each passes in dark and light
