# docs: 10-Screen-summaries.md § 09 · Change requests; 02-PRD.md § Change requests, AC-13; ux-screens/dark/09-Change-requests.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/change-requests.tsx, apps/web/src/features/change-requests/
# done: How to try it: open /p/<project>/change-requests in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The list shows each CR with status and target". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/change-requests/.
@task:P5-CR-08 @phase:5 @module:change-requests @feature:change-requests @area:frontend @size:M
@depends:P5-CR-04,P1-SHELL-03 @req:CR-01,CR-02 @ac:AC-13 @nfr:NFR-11
@screen:09-Change-requests @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Change requests screen: list and impact panel
  As a tech lead
  I want the list of change requests with status and an impact panel grouped by type
  So that I see what a change touches before I decide

  Background:
    Given I am the tech lead of "Trackonomy staffing" with CR-005 to CR-009

  @positive
  Scenario: The list shows each CR with status and target
    When I open Change requests
    Then I see "CR-005" to "CR-009" with status and the document each targets

  @positive
  Scenario: AC-13: the impact panel lists tables, APIs, tasks and tests
    When I open "CR-007"
    Then the impact panel lists affected tables, APIs, tasks and tests with their IDs

  @negative
  Scenario: An impact still running shows progress, not an empty list
    Given the impact job is running
    When I open "CR-009"
    Then I see "Working out the impact" with a status text

  @negative
  Scenario: A load error shows Retry
    Given the change request query fails
    When I open the screen
    Then I see the problem title and "Retry"

  @affected
  Scenario: The sidebar badge shows the open count
    When a CR is decided
    Then the "3" badge on Change requests updates

  @a11y
  Scenario: The impact panel is keyboard operable
    When I tab through the impact groups
    Then each group is named and axe passes
