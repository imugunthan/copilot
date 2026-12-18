# docs: 02-PRD.md § UX Prototype; 10-Screen-summaries.md § 06 · UX Prototype; ux-screens/dark/06-UX-prototype.png, ux-screens/states/06a-*.png, 06b-*.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/ux.tsx, apps/web/src/features/prototype/
# done: How to try it: open /p/<project>/prototype in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The prototype renders with the screen list". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/prototype/.
@task:P3-UX-06 @phase:3 @module:prototype @feature:review-prototype @area:frontend @size:M
@depends:P3-UX-04,P3-UX-05,P1-SHELL-03 @req:UX-01,UX-02,UX-03,UX-04 @ac:AC-07 @nfr:NFR-10,NFR-11
@screen:06-UX-prototype @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases,sse-streaming-ui
Feature: Build the UX Prototype screen
  As a product owner
  I want the prototype in a frame with a device switcher, a screen list and Share
  So that I review the design inside the app and send it to reviewers

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: The prototype renders with the screen list
    When I open UX Prototype
    Then the prototype renders in a frame and the screen list shows 13 screens
    And "Desktop", "Tablet" and "Mobile" switch the frame width

  @positive
  Scenario: Share sends a view link
    When I choose "Share" and "Project members"
    Then a toast says the link is ready and shows "Copy link"

  @negative
  Scenario: No prototype shows the add choices
    Given no prototype exists
    When I open UX Prototype
    Then I see "Add by URL" and "Upload HTML"

  @negative
  Scenario: A blocked frame shows a clear message with Retry
    Given the sandbox origin does not respond
    When the frame loads
    Then I see "The prototype could not load" and "Retry"

  @affected
  Scenario: A new prototype marks the Spec Pack impacted on the Overview
    When I upload a new prototype
    Then the Overview shows "UX review impacted"

  @a11y
  Scenario: The frame has a title and full screen is keyboard operable
    When I tab to "Full screen" and press Enter
    Then the frame opens full screen and Escape closes it and axe reports no serious violations
