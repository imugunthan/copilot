# docs: 02-PRD.md § Product Definition (item 3); 14-State-management.md; ux-screens/states/04c-PD-detailed-AI-PD.png, 04d-PD-requirement-register.png; 07b-Best-practices-frontend.md § Performance
# paths: apps/web/src/features/pd/AiPdTab.tsx, apps/web/src/features/pd/RegisterTab.tsx
# done: How to try it: open /p/<project>/pd in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The AI PD lists requirements with their rule and what we know". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/pd/AiPdTab.tsx.
# note: The prototype register has a "Type" column (Workflow, Business rule…) and a "Downstream" column; the schema has module, priority and status only. OP-16. "Regenerate section" has no API (OP-17); render disabled.
@task:P2-PD-09 @phase:2 @module:product-definition @feature:review-and-approve-pd @area:frontend @size:M
@depends:P2-PD-08,P2-REQ-02 @req:PD-03 @nfr:NFR-11
@screen:04-Product-definition @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Detailed AI PD and Requirement register tabs
  As a product owner
  I want the Detailed AI PD with its requirement list and the register as a filterable table
  So that I check the detailed rules and the single register that both forms come from

  Background:
    Given I am the product owner of "Trackonomy staffing" with register r5 of 98 requirements

  @positive
  Scenario: The AI PD lists requirements with their rule and what we know
    When I open "Detailed AI PD" and select "PD-REQ-014"
    Then I see "Escalate residual demand to recruitment", "Business rule", "In review" and the sources "RFP p.12", "Discovery call 14:22", "CR-007"
    And "What we know" shows Confirmed, Proposed and Unknown items

  @positive
  Scenario: The register filters All, In review and Has unknowns
    When I choose "In review" in the register
    Then only requirements in review are listed, including "PD-REQ-014" and "PD-REQ-015"

  @negative
  Scenario: A register that fails to load shows Retry and keeps the tabs
    Given the requirements query fails
    When I open "Requirement register"
    Then I see the problem title and "Retry" and the other tabs still work

  @affected
  Scenario: Opening a requirement goes to its detail route
    When I choose "Open requirement" on "PD-REQ-014"
    Then the URL is ".../pd/requirements/PD-REQ-014"

  @affected
  Scenario: Long registers stay fast
    Given 98 requirements and 100 rows in the viewport
    When I scroll the register
    Then the list is virtualised and scrolling stays responsive
