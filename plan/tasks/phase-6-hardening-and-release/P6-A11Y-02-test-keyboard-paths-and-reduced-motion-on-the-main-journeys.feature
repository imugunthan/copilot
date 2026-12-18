# docs: 07-UX-references.md § Interaction rules; 07b-Best-practices-frontend.md § Accessibility
# paths: apps/web/e2e/keyboard.spec.ts
# done: How to try it: run the suite yourself: apps/web/e2e/keyboard.spec.ts (journeys: npx playwright test apps/web/e2e/keyboard.spec.ts against the compose stack). It must pass for the phase gate.
@task:P6-A11Y-02 @phase:6 @module:accessibility @feature:meet-accessibility @area:test @size:S
@depends:P6-A11Y-01 @nfr:NFR-11
@skills:playwright-e2e
Feature: Test keyboard paths and reduced motion on the main journeys
  As a product owner
  I want the four main journeys run with the keyboard only and with reduced motion on
  So that the product works without a mouse

  @positive
  Scenario: Sources to PD runs with the keyboard only
    When I run the Sources to PD journey using Tab, Enter and Escape
    Then every step completes and focus is always visible

  @negative
  Scenario: A dialog that loses focus on close fails the test
    Given a dialog does not return focus
    When the test closes it
    Then the test fails naming the dialog

  @affected
  Scenario: Reduced motion turns off the typing animation and transitions
    Given "prefers-reduced-motion" is set
    When the chat drawer streams
    Then no typing animation plays
