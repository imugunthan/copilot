# docs: 10-Screen-summaries.md § 12 · Skills; ux-screens/dark/12-Skills.png
# paths: apps/web/src/features/skills/TestPanel.tsx, apps/web/src/features/skills/VersionDiff.tsx
# done: How to try it: open /admin/skills in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The test panel shows output and checks". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/skills/TestPanel.tsx.
@task:P3-SKILL-06 @phase:3 @module:skills @feature:configure-skills @area:frontend @size:M
@depends:P3-SKILL-05,P3-SKILL-03 @req:SK-01 @nfr:NFR-11
@screen:12-Skills @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the skill test panel and version diff
  As a workspace admin
  I want a panel to run a skill version on a sample and a diff of two versions
  So that I can compare versions and test one before activating it

  Background:
    Given I am a workspace admin of "Reckonsys"

  @positive
  Scenario: The test panel shows output and checks
    When I choose "Test" on v4 with the sample "Staffing_policy.docx"
    Then I see the output and each check as "Passed" or "Failed" with text

  @negative
  Scenario: A budget error shows the problem title
    Given the budget is spent
    When I choose "Test"
    Then a toast shows the problem title

  @negative
  Scenario: No sample selected disables the Test button
    When no sample is selected
    Then "Test" is disabled with a reason

  @affected
  Scenario: The diff shows added and removed lines between v3 and v4
    When I compare v3 and v4
    Then added lines are green and removed lines red and both have a text marker

  @a11y
  Scenario: Diff lines are readable by screen readers
    When I read the diff
    Then added and removed lines are announced "added" and "removed"
