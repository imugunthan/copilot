# docs: 02-PRD.md § LLM providers; 10-Screen-summaries.md § 11 · LLM providers; 13-Router-design.md (/admin/llm-providers); ux-screens/dark/11-LLM-providers.png
# paths: apps/web/src/routes/w.$workspaceSlug/admin/llm-providers.tsx, apps/web/src/features/llm-admin/
# done: How to try it: open /admin/llm-providers in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Anthropic shows its key ending and last test". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/llm-admin/.
@task:P1-ADMIN-01 @phase:1 @module:llm-admin @feature:configure-llm-providers @area:frontend @size:M
@depends:P1-SHELL-03,P1-LLM-05 @req:LLM-01 @ac:AC-15 @nfr:NFR-02,NFR-11
@screen:11-LLM-providers @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the LLM providers screen: provider cards and key flows
  As a workspace admin
  I want one card per provider where I add, test, replace or remove a key
  So that I connect the providers my client allows without ever seeing a key again

  Background:
    Given I am the workspace admin of "Reckonsys"

  @positive
  Scenario: Anthropic shows its key ending and last test
    When I open LLM providers
    Then the Anthropic card shows "Key ending a91F", "Connected" and "last test passed"
    And OpenAI, Azure OpenAI and Google Vertex AI show "Not connected"

  @positive
  Scenario: Test and save adds a key and shows only the last four
    When I paste a valid OpenAI key and choose "Test and save"
    Then the card shows "Connected" and the key field is empty again

  @negative
  Scenario: A rejected key shows the provider error and saves nothing
    When the test fails
    Then the card keeps "Not connected" and shows the problem title

  @negative
  Scenario: Azure needs endpoint, deployment and key
    When I choose "Add key" for Azure OpenAI with no deployment name
    Then the form shows "Enter the deployment name" and does not submit

  @affected
  Scenario: Removing a key updates the default model choices
    When I remove the Anthropic key
    Then the default and fallback model lists no longer offer Anthropic models

  @a11y
  Scenario: The screen passes accessibility checks
    When axe runs on the screen in dark and light
    Then there are no serious or critical violations and status is not shown by colour alone
