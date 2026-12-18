# docs: 10-Screen-summaries.md § 12 · Skills; 02-PRD.md § Skills; ux-screens/dark/12-Skills.png
# paths: apps/web/src/routes/w.$workspaceSlug/skills.tsx, apps/web/src/features/skills/
# done: How to try it: open /admin/skills in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The list shows 11 templates with the active version". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/skills/.
@task:P3-SKILL-05 @phase:3 @module:skills @feature:configure-skills @area:frontend @size:M
@depends:P3-SKILL-01,P3-SKILL-02,P1-SHELL-03 @req:SK-01 @nfr:NFR-11
@screen:12-Skills @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Skills screen: list and editor
  As a workspace admin
  I want the list of skills with status and the editor with instructions, checks and version history
  So that I can improve how a document is made and see which version made what

  Background:
    Given I am a workspace admin of "Reckonsys"

  @positive
  Scenario: The list shows 11 templates with the active version
    When I open Skills
    Then I see a row per template with name, "v3", status and the models used

  @positive
  Scenario: Saving creates a new version and keeps the old one listed
    When I edit "pd-discovery" instructions and choose "Save as new version"
    Then "v4" is active and "v3" stays in the history

  @negative
  Scenario: Only admins can save; others see read-only
    Given I am an "engineer"
    When I open Skills
    Then the editor is read-only and "Save as new version" is not shown

  @negative
  Scenario: A validation error is shown on the field
    When I set temperature to 1.5 and save
    Then I see the field error and nothing is saved

  @affected
  Scenario: A saved version appears in the document footers
    When I activate v4
    Then new outputs show "pd-discovery v4"

  @a11y
  Scenario: The editor is keyboard operable
    When I tab through the editor and history
    Then axe reports no serious violations
