# docs: 02-PRD.md § Sources; 07-UX-references.md § Product components to build (Open question row); 10-Screen-summaries.md § 03 · Sources; ux-screens/dark/03-Sources.png
# paths: apps/web/src/features/questions/, apps/web/src/components/OpenQuestionRow.tsx
# done: How to try it: open /p/<project>/sources in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Questions show code, source, locator and status". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/questions/.
@task:P2-QST-05 @phase:2 @module:questions @feature:answer-open-questions @area:frontend @size:M
@depends:P2-SRC-12,P2-QST-03,P2-QST-04 @req:SRC-05,SRC-06 @nfr:NFR-11
@screen:03-Sources @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the open-question list and the defer dialog
  As a product owner
  I want the open questions on the left of Sources, each with its source and an Answer and Defer button
  So that I can close gaps right next to the sources that raised them

  Background:
    Given I am the product owner of "Trackonomy staffing" with 7 open questions

  @positive
  Scenario: Questions show code, source, locator and status
    When I open Sources
    Then I see "Open questions found" with 7 rows
    And "Q-02" reads "Trackonomy_RFP_v2.pdf · p.12" and "Does a partial internal match count as an allocation?"
    And "0 of 7 answered" shows next to "Answer all (7)"

  @negative
  Scenario: A defer reason is required
    When I choose "Defer" on "Q-05" and confirm with an empty reason
    Then the dialog stays open with "Give a reason of at least 3 characters"

  @negative
  Scenario: An API error keeps the dialog and shows a toast
    Given deferring fails with a server error
    When I confirm a reason
    Then a toast shows the problem title and my reason text is still in the field

  @negative
  Scenario: An empty list says what to do next
    Given there are no open questions
    When I open Sources
    Then I see one line "No open questions. Generate the product definition" with that action

  @affected
  Scenario: Deferring updates the Overview badge and the count
    When I defer "Q-05" with "Client to confirm"
    Then the row shows "Deferred" and the Overview open-unknowns count refreshes

  @a11y
  Scenario: Question rows are keyboard operable
    When I tab to "Answer" on "Q-04" and press Enter
    Then the chat drawer opens and focus returns to that button when it closes
