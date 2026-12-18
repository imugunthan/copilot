# docs: 10-Screen-summaries.md § 09 · Change requests; 02-PRD.md § Change requests; ux-screens/dark/09-Change-requests.png, ux-screens/states/
# paths: apps/web/src/features/change-requests/DecisionPanel.tsx, apps/web/src/features/change-requests/RaiseDialog.tsx
# done: How to try it: open /p/<project>/change-requests in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Approve CR-007 with a reason". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/change-requests/DecisionPanel.tsx.
# note: The prototype lifecycle (submitted, assessing, approved, implementing, verified, closed) has API transitions only for approve and reject (OP-29). Show later steps read-only.
@task:P5-CR-09 @phase:5 @module:change-requests @feature:change-requests @area:frontend @size:M
@depends:P5-CR-08,P5-CR-05 @req:CR-01,CR-03 @nfr:NFR-11
@screen:09-Change-requests @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the decision panel, raise dialog and lifecycle
  As a product owner
  I want to raise a change request, approve or reject with a reason and follow it until it is closed
  So that every change has an owner, a reason and a history

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: Approve CR-007 with a reason
    When I choose "Approve" on "CR-007" and enter "Client agreed on 9 Dec"
    Then "CR-007" shows "Approved" and the banner on the Overview names the changed requirements

  @positive
  Scenario: Raise a change request against an approved version
    When I choose "New change request", pick "TDD r3" and enter a title and reason
    Then "CR-010" appears with status "Submitted"

  @negative
  Scenario: Approve is disabled without a reason
    When the reason is empty
    Then "Approve" is disabled with "Give a reason"

  @negative
  Scenario: A non-owner sees the decision as read-only
    Given I am an "engineer"
    When I open "CR-007"
    Then no Approve or Reject buttons show

  @affected
  Scenario: Approving updates Spec Pack, Tasks and the Overview
    When I approve
    Then the Spec Pack shows "Impacted" and affected tasks show "Rework"

  @a11y
  Scenario: The dialogs are keyboard operable
    When I use only the keyboard
    Then I can raise, approve and cancel and focus returns to the trigger
