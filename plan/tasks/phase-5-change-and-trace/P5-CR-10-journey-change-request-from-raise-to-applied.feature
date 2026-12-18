# docs: 16-Test-strategy.md § End-to-end journeys (Change request); playwright-e2e SKILL
# paths: apps/web/e2e/change-request.spec.ts
# done: How to try it: run the suite yourself: apps/web/e2e/change-request.spec.ts (journeys: npx playwright test apps/web/e2e/change-request.spec.ts against the compose stack). It must pass for the phase gate.
@task:P5-CR-10 @phase:5 @module:change-requests @feature:change-requests @area:test @size:M
@depends:P5-CR-09,P5-CR-06,P5-TRACE-04 @req:CR-03 @ac:AC-13
@skills:playwright-e2e,task-bundle-workflow
Feature: Journey: change request from raise to applied
  As a tech lead
  I want the change path run in a browser from raise to rework flags
  So that gate G5 proves a change flows through documents, tasks and the trace

  @positive @e2e
  Scenario: Raise, see impact, approve, see rework
    Given the seeded project with TDD r3 approved and tasks created
    When I raise "CR-010" against the data model section, read its impact, and the product owner approves it
    Then affected tasks show "Rework" and the Spec Pack shows "Impacted"

  @negative
  Scenario: A CR against a draft is refused in the dialog
    When I pick a draft version
    Then the dialog says only approved versions can change

  @affected
  Scenario: Traceability shows the new link
    When the change is applied
    Then the Traceability row for "PD-REQ-014" shows "CR-010"

  @a11y
  Scenario: Change requests passes axe
    When axe runs
    Then there are no serious violations
