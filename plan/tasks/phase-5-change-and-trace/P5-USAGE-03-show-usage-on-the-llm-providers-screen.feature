# docs: 02-PRD.md § LLM providers; 10-Screen-summaries.md § 11 · LLM providers; ux-screens/dark/11-LLM-providers.png
# paths: apps/web/src/features/llm-admin/UsagePanel.tsx
# done: How to try it: open /admin/llm-providers in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The panel shows tokens, cost and budget". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/llm-admin/UsagePanel.tsx.
# note: The prototype shows no usage panel on the LLM providers board (OP-31). Built as a section below the provider list.
@task:P5-USAGE-03 @phase:5 @module:usage @feature:track-usage @area:frontend @size:S
@depends:P5-USAGE-01,P1-ADMIN-02 @req:LLM-03 @nfr:NFR-11
@screen:11-LLM-providers @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Show usage on the LLM providers screen
  As a workspace admin
  I want a usage section with tokens, cost and the budget bar per provider
  So that I see spend next to the providers I set up

  Background:
    Given I am a workspace admin of "Reckonsys"

  @positive
  Scenario: The panel shows tokens, cost and budget
    When I open LLM providers
    Then I see tokens and cost per provider and a budget bar with a value in text

  @negative
  Scenario: A usage error shows Retry without hiding the providers
    Given the usage query fails
    When I open the screen
    Then the provider list still shows and the panel shows "Retry"

  @affected
  Scenario: Reaching 80% shows a warning banner
    Given usage is 80% of the budget
    When I open the screen
    Then a banner says "80% of the monthly budget is used"

  @a11y
  Scenario: The budget bar is readable without colour
    When axe runs
    Then the bar has a text value and there are no serious violations
