# docs: 02-PRD.md § Tasks (items 5, 6); 10-Screen-summaries.md § 08b · Tasks; ux-screens/dark/08b-Tasks.png
# paths: apps/web/src/features/tasks/SendButton.tsx, apps/web/src/features/tasks/csv.ts
# done: How to try it: open /p/<project>/tasks in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Send ready tasks confirms the count and the Blocked ones left out". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/tasks/SendButton.tsx.
# note: Jira and Linear export have no API; only CSV is built (OP-23). TK-07 stays Could.
@task:P4-TASK-10 @phase:4 @module:tasks @feature:send-tasks-to-agent @area:frontend @size:M
@depends:P4-TASK-08,P4-TASK-07 @req:TK-06,TK-07 @ac:AC-12 @nfr:NFR-11
@screen:08b-Tasks @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build Send ready tasks, pull commands and CSV export
  As a tech lead
  I want a Send ready tasks button with a confirmation, a copy-able pull command per task and a CSV export
  So that I hand work to an agent and keep a copy in a spreadsheet

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: Send ready tasks confirms the count and the Blocked ones left out
    Given 5 tasks are Ready and 3 are Blocked
    When I choose "Send ready tasks"
    Then a dialog says "Send 5 ready tasks. 3 blocked tasks stay" and on confirm shows each pull command

  @positive
  Scenario: CSV export downloads the visible tasks
    When I choose "Export CSV"
    Then a file downloads with columns code, title, module, feature, status

  @negative
  Scenario: A send failure shows the problem and sends nothing
    Given the send call fails
    When I confirm
    Then a toast shows the problem title and statuses are unchanged

  @affected
  Scenario: Statuses update after a send
    When the send succeeds
    Then the 5 tasks show "With agent"

  @a11y
  Scenario: The dialog is keyboard operable
    When I use only the keyboard
    Then I can confirm or cancel and focus returns to the button
