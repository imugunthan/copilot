# docs: 10-Screen-summaries.md § 08b · Tasks; 02-PRD.md AC-11; ux-screens/dark/08b-Tasks.png
# paths: apps/web/src/features/tasks/TaskPanel.tsx, apps/web/src/features/tasks/TestsList.tsx
# done: How to try it: open /p/<project>/tasks in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "AC-11: the panel lists positive, negative and affected tests". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/tasks/TaskPanel.tsx.
@task:P4-TASK-09 @phase:4 @module:tasks @feature:create-tasks @area:frontend @size:M
@depends:P4-TASK-08 @req:TK-02,TK-03,TK-04 @ac:AC-11 @nfr:NFR-11
@screen:08b-Tasks @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the task detail with unit and integration tests
  As a tech lead
  I want a task panel with its artifacts, dependencies, affected modules and tests
  So that I can check a task before sending it

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: AC-11: the panel lists positive, negative and affected tests
    When I open "TASK-211"
    Then I see artifacts, dependencies, affected modules and unit tests marked positive, negative and affected
    And the integration tests show "Run when TASK-211 is implemented"

  @negative
  Scenario: A task with a missing negative test shows a warning
    Given "TASK-251" has no negative test
    When I open it
    Then I see "Missing a negative test"

  @affected
  Scenario: Opening a task keeps the URL in sync
    When I open "TASK-211"
    Then the URL has "task=TASK-211" and Back closes the panel

  @a11y
  Scenario: The panel traps focus and returns it
    When I close it with Escape
    Then focus returns to the task row
