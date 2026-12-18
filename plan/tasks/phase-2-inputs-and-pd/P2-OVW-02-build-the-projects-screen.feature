# docs: 02-PRD.md § Projects and Overview (items 1, 2); 10-Screen-summaries.md § 01 · Projects; ux-screens/dark/01-Projects.png
# paths: apps/web/src/routes/w.$workspaceSlug/projects.tsx, apps/web/src/features/projects/
# done: How to try it: open /projects in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The table lists project, stage, PD revision, Spec Pack and open CRs". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/projects/.
# note: "Needs your review", "Documents generated this month", Export and the stat card totals have no API in the contract (OP-18). Build the table and New project; render the other panels from the list data where possible and the rest as empty states.
@task:P2-OVW-02 @phase:2 @module:overview @feature:manage-projects @area:frontend @size:M
@depends:P1-SHELL-03,P1-PROJ-02 @nfr:NFR-07,NFR-11
@screen:01-Projects @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Projects screen
  As a product owner
  I want the workspace home with stat cards, the project table and a New project dialog
  So that I see what needs attention across all projects and can start a new one

  Background:
    Given I am a member of "Reckonsys" with 3 projects

  @positive
  Scenario: The table lists project, stage, PD revision, Spec Pack and open CRs
    When I open Projects
    Then "Trackonomy staffing" shows stage "Engineering", "r4 approved", "r3 · 2 impacted" and 3 open CRs
    And "Field service scheduling" shows "UX Prototype" and "Vendor onboarding portal" shows "Product definition"

  @positive
  Scenario: New project asks for name, client, product owner and tech lead
    When I choose "New project" and submit "Vendor portal v2", "Trackonomy" and two people
    Then the project appears in the table at stage "Sources"

  @negative
  Scenario: A duplicate name shows the field error
    When I create a project named "Trackonomy staffing"
    Then the dialog stays open with a field error from the API

  @negative
  Scenario: An empty workspace says what to do
    Given no projects exist
    When I open Projects
    Then I see "No projects yet. Create the first one" with "New project"

  @affected
  Scenario: The new project appears in the project switcher
    When the project is created
    Then the top-bar project switcher lists it

  @a11y
  Scenario: The table is keyboard operable
    When I tab to a project row and press Enter
    Then its Overview opens and axe reports no serious violations
