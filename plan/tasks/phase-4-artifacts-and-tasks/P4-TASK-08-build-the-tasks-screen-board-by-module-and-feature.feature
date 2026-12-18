# docs: 10-Screen-summaries.md § 08b · Tasks; 02-PRD.md § Tasks; ux-screens/dark/08b-Tasks.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/tasks.tsx, apps/web/src/features/tasks/
# done: How to try it: open /p/<project>/tasks in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Group by module or by feature". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/tasks/.
@task:P4-TASK-08 @phase:4 @module:tasks @feature:create-tasks @area:frontend @size:M
@depends:P4-TASK-06,P4-ART-09 @req:TK-01,TK-05 @ac:AC-12 @nfr:NFR-11
@screen:08b-Tasks @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Tasks screen: board by module and feature
  As a tech lead
  I want tasks grouped by module or by feature with status and dependencies
  So that I see what is Ready, Blocked, with an agent or Done

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: Group by module or by feature
    When I open Tasks and choose "By feature"
    Then the URL has "group=feature" and tasks list under their features

  @positive
  Scenario: AC-12: TASK-213 shows Blocked with the reason
    Given "TASK-212" is not Implemented
    When I look at "TASK-213"
    Then it shows "Blocked" and "Waiting for TASK-212"

  @negative
  Scenario: A load error shows Retry
    Given the tasks query fails
    When I open Tasks
    Then I see the problem title and "Retry"

  @affected
  Scenario: Statuses refresh when an agent reports
    When an agent reports "TASK-211" implemented
    Then the board updates without a reload

  @a11y
  Scenario: The board is keyboard operable
    When I tab through tasks
    Then each has a name and status text and axe passes
