# docs: 10-Screen-summaries.md § 10 · Traceability; 02-PRD.md § Traceability, AC-14; ux-screens/dark/10-Traceability.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/trace.tsx, apps/web/src/features/trace/
# done: How to try it: open /p/<project>/trace in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The matrix shows each requirement with its chain". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/trace/.
@task:P5-TRACE-03 @phase:5 @module:traceability @feature:traceability @area:frontend @size:M
@depends:P5-TRACE-01,P1-SHELL-03 @req:TR-01,TR-02 @ac:AC-14 @nfr:NFR-11
@screen:10-Traceability @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Traceability screen: matrix and gap filter
  As a tech lead
  I want the matrix of source to test with filters for gaps, impacted rows and module
  So that I find what is missing before release

  Background:
    Given I am the tech lead of "Trackonomy staffing"

  @positive
  Scenario: The matrix shows each requirement with its chain
    When I open Traceability
    Then each row shows Source, Requirement, Section, Artifact, Task and Test with ID chips

  @positive
  Scenario: AC-14: the gaps filter lists "No task"
    When I choose "Gaps only"
    Then "PD-REQ-051" is listed with "No task" and the URL has "gaps=true"

  @negative
  Scenario: A load error shows Retry
    Given the trace query fails
    When I open the screen
    Then I see the problem title and "Retry"

  @affected
  Scenario: Chips link to the item
    When I choose "TASK-118"
    Then the Tasks screen opens with that task

  @affected
  Scenario: Long matrices stay fast
    Given 98 requirements
    When I scroll
    Then the table is virtualised

  @a11y
  Scenario: Missing links are text, not only colour
    When axe runs
    Then each gap says "No task" or "No test" and there are no serious violations
