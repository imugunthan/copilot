# docs: 10-Screen-summaries.md § 05 · Requirement detail; 02-PRD.md § Product Definition (item 4); ux-screens/dark/05-Requirement-detail.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/pd.requirements.$code.tsx, apps/web/src/features/requirements/
# done: How to try it: open /p/<project>/pd/requirements/<code> in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "PD-REQ-014 shows the changes in r5 and its trace strip". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/requirements/.
# note: "Approve r5" on one requirement and "Request changes" have no API (approveVersion locks a whole version; change requests are P5). Render Request changes as a link to a new change request once P5-CR-09 exists; hide per-requirement Approve until OP-14 is decided.
@task:P2-REQ-04 @phase:2 @module:requirements @feature:review-and-approve-pd @area:frontend @size:M
@depends:P2-REQ-02,P2-PD-08 @req:PD-03,PD-04 @ac:AC-05 @nfr:NFR-11
@screen:05-Requirement-detail @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Requirement detail screen
  As a product owner
  I want one requirement with its r4 and r5 text, trace strip, status history and the open unknown that blocks it
  So that I can decide whether to approve, request a change or answer the unknown

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: PD-REQ-014 shows the changes in r5 and its trace strip
    When I open "PD-REQ-014"
    Then I see "Escalate residual demand to recruitment", "r5 in review" and "Impacted downstream"
    And "R4 · Approved 9 Dec" next to "R5 · Candidate"
    And the strip Source RFP p.12, PD PD-REQ-014, UX UX-006, PRD FR-031, TDD API-07, ADR ADR-004, Task TASK-118, Test TEST-052

  @positive
  Scenario: The open unknown can be answered or deferred
    Given the unknown "Who is the delegate when the delivery manager is away?"
    When I type "The project's account lead" and choose "Save answer"
    Then the unknown shows as answered

  @negative
  Scenario: An unknown requirement code shows Not found
    When I open "PD-REQ-999"
    Then I see the Not found page

  @affected
  Scenario: ID chips link to the linked items
    When I choose "FR-031" in the strip
    Then I open the PRD at that section

  @a11y
  Scenario: The trace strip is readable by screen readers
    When axe runs and I read the strip with a screen reader
    Then each step announces its type and ID and amber links announce "needs review"
