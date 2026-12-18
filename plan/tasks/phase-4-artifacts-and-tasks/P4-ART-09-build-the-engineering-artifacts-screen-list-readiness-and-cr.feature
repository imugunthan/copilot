# docs: 10-Screen-summaries.md § 08 · Engineering artifacts; 02-PRD.md AC-10; ux-screens/dark/08-Engineering-artifacts.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/artifacts.tsx, apps/web/src/features/artifacts/
# done: How to try it: open /p/<project>/artifacts in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The list shows 17 artifacts with readiness". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/artifacts/.
@task:P4-ART-09 @phase:4 @module:artifacts @feature:generate-artifacts @area:frontend @size:M
@depends:P4-ART-08,P1-SHELL-03 @req:EA-01,EA-02,EA-04 @ac:AC-10 @nfr:NFR-11
@screen:08-Engineering-artifacts @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Engineering artifacts screen: list, readiness and Create tasks gate
  As a tech lead
  I want the 17 artifacts as a list with status, a banner of what is missing and a Create tasks button
  So that I know when engineering can start

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: The list shows 17 artifacts with readiness
    When I open Engineering artifacts
    Then I see 17 artifacts with status "Ready", "Generating" or "Failed" and a "Download all" button

  @positive
  Scenario: AC-10: 14 of 17 ready disables Create tasks and names the 3
    Given 14 of 17 artifacts are ready
    When I open Engineering artifacts
    Then "Create tasks" is disabled and the banner names the 3 missing artifacts

  @negative
  Scenario: A failed artifact shows its reason and Regenerate
    Given "postman" failed
    When I open the list
    Then its row shows the reason and "Regenerate"

  @affected
  Scenario: Regenerate keeps the previous version selectable
    When I regenerate "openapi"
    Then the version picker lists v2 and v1

  @a11y
  Scenario: Status is shown as text and the list is keyboard operable
    When axe runs
    Then there are no serious violations
