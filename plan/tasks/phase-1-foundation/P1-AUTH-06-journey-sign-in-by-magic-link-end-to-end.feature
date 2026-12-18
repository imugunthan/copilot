# docs: 16-Test-strategy.md § End-to-end journeys; playwright-e2e SKILL; 15-Authentication.md § Magic link
# paths: apps/web/e2e/sign-in.spec.ts, apps/web/e2e/helpers/mailpit.ts
# done: How to try it: run the suite yourself: apps/web/e2e/sign-in.spec.ts (journeys: npx playwright test apps/web/e2e/sign-in.spec.ts against the compose stack). It must pass for the phase gate.
@task:P1-AUTH-06 @phase:1 @module:auth @feature:sign-in @area:test @size:M
@depends:P1-SHELL-04,P1-AUTH-02,P1-AUTH-04 @nfr:NFR-04
@skills:playwright-e2e,task-bundle-workflow
Feature: Journey: sign in by magic link end to end
  As a product owner
  I want to sign in through the real screen and land on Projects
  So that the first gate journey proves sign-in works across web, API and mail

  @positive @e2e
  Scenario: Magic link sign-in lands on Projects
    Given the compose stack runs with Mailpit
    When I enter "mugunthan@reckonsys.com" on the sign-in screen and open the emailed link
    Then I land on "/w/reckonsys/projects" and see "Projects"

  @negative
  Scenario: An expired link shows the error and offers a new one
    When I open a link that is 16 minutes old
    Then the sign-in screen shows "This link has expired" and a "Send a new link" button

  @affected
  Scenario: The theme and session survive a reload
    When I switch to the light theme and reload
    Then I stay signed in and the light theme is kept

  @a11y
  Scenario: The sign-in and Projects screens pass axe
    When axe runs on both screens
    Then there are no serious or critical violations
