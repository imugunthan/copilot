# docs: 02-PRD.md AC-09; ux-screens/states/07c-*.png; 07-UX-references.md § Interaction rules
# paths: apps/web/src/features/spec-pack/CompareView.tsx
# done: How to try it: open /p/<project>/spec-pack in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "AC-09: r4 and base r3 show added green and removed red". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/spec-pack/CompareView.tsx.
@task:P3-DOC-03 @phase:3 @module:documents @feature:compare-versions @area:frontend @size:M
@depends:P3-DOC-02,P3-DOC-01 @req:SP-05 @ac:AC-09 @nfr:NFR-11
@screen:07-Spec-Pack @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the compare view
  As a product owner
  I want two versions side by side, with changes marked in the preview and the Markdown
  So that I can review a revision quickly

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: AC-09: r4 and base r3 show added green and removed red
    Given the PRD has r3 and r4
    When I pick r4 and base r3
    Then both show side by side and added lines are green, removed lines red, in preview and in Markdown

  @negative
  Scenario: Choosing the same version for both sides shows a notice
    When I pick r4 for both
    Then I see "These are the same version" and no diff

  @negative
  Scenario: A compare error shows Retry
    Given the compare call fails
    When I pick two versions
    Then I see the problem title and "Retry"

  @affected
  Scenario: Changes are grouped under their section headings
    When the diff loads
    Then changes list under headings such as "Changed" and "Only in r3"

  @a11y
  Scenario: Added and removed lines have text markers
    When axe runs
    Then each changed line has "+" or "-" text and passes contrast in dark and light
