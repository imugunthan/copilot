# docs: 02-PRD.md § Product Definition; 10-Screen-summaries.md § 04 · Product definition; 13-Router-design.md (/pd?tab=); ux-screens/dark/04-Product-definition.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/pd.tsx, apps/web/src/features/pd/
# done: How to try it: open /p/<project>/pd in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The Human PD shows with chips and the section list". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/pd/.
# note: Section review status has no API (OP-14). Build the panel from document sections and keep review marks client-side behind a flag until decided.
@task:P2-PD-08 @phase:2 @module:product-definition @feature:review-and-approve-pd @area:frontend @size:M
@depends:P1-SHELL-03,P2-PD-02,P2-PD-03,P2-CHAT-06 @req:PD-01,PD-06 @ac:AC-04 @nfr:NFR-11
@screen:04-Product-definition @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Product definition screen: Human PD, section review and revisions
  As a product owner
  I want the Human PD with its section review list, synchronisation panel and revision chips
  So that I review the PD section by section and see that both forms match the register

  Background:
    Given I am the product owner of "Trackonomy staffing" with PD r4 approved and r5 draft

  @positive
  Scenario: The Human PD shows with chips and the section list
    When I open Product definition
    Then I see the tab "Human-readable PD" with the sections Vision, Problem, Major capabilities, Representative scenario, Boundaries and Key decisions
    And the chips "r4 approved" and "r5 draft" and the sync panel "98 requirements · 23 decisions"

  @positive
  Scenario: AC-04: Generate product definition opens the PD chat first
    Given sources are Ready
    When I choose "Generate product definition" on Sources
    Then the chat drawer opens with "pd-discovery v3" and the first gap question and no PD text is shown

  @negative
  Scenario: Approve is disabled and names what is missing
    Given the sections "Boundaries" and "Key decisions" are In review
    When I look at "Approve r5"
    Then it is disabled with the text "2 sections still in review" next to it

  @negative
  Scenario: A load error shows Retry
    Given the documents query fails
    When I open the screen
    Then I see the problem title and "Retry"

  @affected
  Scenario: A Stale badge shows when a source was removed
    Given a source was removed
    When I open the screen
    Then the PD shows a "Stale" badge with the reason

  @a11y
  Scenario: Tabs and sections are keyboard operable
    When I use arrow keys on the tabs
    Then focus moves between tabs and axe reports no serious violations
