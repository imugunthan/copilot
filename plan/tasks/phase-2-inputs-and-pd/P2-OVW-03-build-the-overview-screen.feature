# docs: 10-Screen-summaries.md § 02 · Overview; 02-PRD.md § Projects and Overview (item 3); 14-State-management.md § Cache settings; ux-screens/dark/02-Overview.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/index.tsx, apps/web/src/features/overview/
# done: How to try it: open /p/<project> in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The stage strip and stat cards show the project state". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/overview/.
# note: Show the live source count from the sources list in both places (OP-12: prototype said 9 on Overview and 6 on Sources).
@task:P2-OVW-03 @phase:2 @module:overview @feature:manage-projects @area:frontend @size:M
@depends:P2-OVW-01,P2-OVW-02 @req:SRC-07 @ac:AC-03 @nfr:NFR-07,NFR-11
@screen:02-Overview @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Overview screen
  As a product owner
  I want the six-stage strip, stat cards, requirement maturity and recent activity for one project
  So that I know the project's state and what blocks it at a glance

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: The stage strip and stat cards show the project state
    When I open the Overview
    Then I see the six stages with "Done", "12 in review", "1 impacted", "2 impacted", "In progress" and "Not started"
    And the cards "98 requirements", "7 open unknowns", "3 of 5 slices ready for agents" and "9 tasks verified"

  @positive
  Scenario: The change banner names the approved change and what it affects
    Given CR-007 is approved
    When I open the Overview
    Then the banner says "CR-007 is approved. PD-REQ-014 and PD-REQ-015 changed"

  @negative
  Scenario: A stale PD shows as an open item with a Stale badge
    Given a source was removed
    When I open the Overview
    Then the open items list the stale PD

  @negative
  Scenario: Load failure shows Retry
    Given the overview query fails
    When I open the Overview
    Then I see the problem title and "Retry"

  @affected
  Scenario: The sidebar badges come from the same query
    When the overview refreshes after answering a question
    Then the "12" Product definition badge and the "3" Change requests badge update

  @a11y
  Scenario: Stats and bars are readable without colour
    When axe runs
    Then each bar and status has a text value and there are no serious violations
