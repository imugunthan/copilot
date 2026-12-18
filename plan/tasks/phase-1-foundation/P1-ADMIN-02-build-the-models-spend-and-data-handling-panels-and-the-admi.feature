# docs: 02-PRD.md § LLM providers (items 3, 4); 10-Screen-summaries.md § 11 · LLM providers; 14-State-management.md § Optimistic updates; ux-screens/dark/11-LLM-providers.png
# paths: apps/web/src/features/llm-admin/, apps/web/e2e/admin-providers.spec.ts
# done: How to try it: open /admin/llm-providers in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Save models stores the default and the fallback". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/llm-admin/.
# note: Gate G1 journey. Prototype has one default and one fallback model; PRD has five task types. Open point OP-05.
@task:P1-ADMIN-02 @phase:1 @module:llm-admin @feature:configure-llm-providers @area:frontend @size:M
@depends:P1-ADMIN-01,P1-LLM-06 @req:LLM-02 @nfr:NFR-03,NFR-11
@screen:11-LLM-providers @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases,playwright-e2e
Feature: Build the models, spend and data-handling panels, and the admin journey
  As a workspace admin
  I want to set default and fallback models, see spend against budget and switch data handling
  So that generation uses my chosen models inside my budget and privacy rules

  Background:
    Given I am the workspace admin of "Reckonsys"

  @positive
  Scenario: Save models stores the default and the fallback
    When I pick "Claude Opus 5.5 · Anthropic" as default and "Claude Sonnet 5.5 · Anthropic" as fallback and choose "Save models"
    Then a toast confirms and a reload shows both choices

  @positive
  Scenario: Spend shows 64 percent of the 2,000 dollar budget
    Given usage of 1,284 dollars this month and a budget of 2,000
    When I open the screen
    Then I see "$1,284", "64%", "Budget $2,000" and the reset date

  @negative
  Scenario: A failed save rolls the switch back and names the problem
    Given the API refuses the change
    When I turn off "Keep prompts and outputs for audit"
    Then the switch returns to on and a toast shows the problem title

  @affected
  Scenario: Switches apply at once without a reload
    When I turn on "Remove personal names before sending"
    Then the switch stays on after a refetch

  @positive @e2e
  Scenario: Admin journey: add a key then only its last four show
    When I add an OpenAI key, reload and open the screen
    Then I see "Key ending" and the last four characters and never the key
