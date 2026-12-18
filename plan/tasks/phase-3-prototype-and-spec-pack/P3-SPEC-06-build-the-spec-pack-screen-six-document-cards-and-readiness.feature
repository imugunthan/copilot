# docs: 10-Screen-summaries.md § 07 · Spec Pack; 02-PRD.md § Spec Pack; ux-screens/dark/07-Spec-Pack.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/spec-pack.tsx, apps/web/src/features/spec-pack/
# done: How to try it: open /p/<project>/spec-pack in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The six cards show status and counts". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/spec-pack/.
# note: "Export" and "Hand off to engineering" have no API; render Hand off as a link to Engineering artifacts and Export disabled (OP-18).
@task:P3-SPEC-06 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:frontend @size:M
@depends:P3-SPEC-03,P1-SHELL-03 @req:SP-04,SP-06 @ac:AC-08 @nfr:NFR-11
@screen:07-Spec-Pack @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Spec Pack screen: six document cards and readiness
  As a tech lead
  I want six cards with status, open decisions and a Generate button, plus the manifest
  So that I see which documents are ready, blocked or impacted

  Background:
    Given I am the tech lead of "Trackonomy staffing"

  @positive
  Scenario: The six cards show status and counts
    When I open Spec Pack
    Then I see cards for PRD, TDD, ADR log, Product AI pipeline, Agent pipeline and UX references with revision and status

  @positive
  Scenario: AC-08: TDD Generate is disabled and names two decisions
    Given the TDD session has 2 open blocking decisions
    When I look at the TDD card
    Then "Generate" is disabled and names "D-004" and "D-005"

  @negative
  Scenario: A failed document shows a reason and a Retry
    Given the ADR log failed its checks
    When I open Spec Pack
    Then the card shows "Failed" with the reason and "Generate again"

  @affected
  Scenario: Impacted documents show a badge and the change request
    Given CR-007 is approved
    When I open Spec Pack
    Then the PRD card shows "Impacted" and "CR-007"

  @a11y
  Scenario: Cards are keyboard operable
    When I tab through the cards
    Then each button has a name and axe reports no serious violations
