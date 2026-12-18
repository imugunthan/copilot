# docs: 10-Screen-summaries.md § 03 · Sources; 02-PRD.md § Sources (items 1, 2, 5); 07-UX-references.md § Interaction rules; ux-screens/dark/03-Sources.png, ux-screens/states/03c-Sources-remove-source-dialog.png
# paths: apps/web/src/routes/w.$workspaceSlug/p.$projectId/sources.tsx, apps/web/src/features/sources/
# done: How to try it: open /p/<project>/sources in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The four input tiles and the source list show". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/sources/.
# note: Shows "Max 100 MB per file" until OP-03 is decided (the prototype says 200 MB). The right column shows the live source count (OP-12: Overview said 9, Sources 6).
@task:P2-SRC-12 @phase:2 @module:sources @feature:add-sources @area:frontend @size:M
@depends:P1-SHELL-03,P2-SRC-04,P2-SRC-11 @req:SRC-01,SRC-02,SRC-03,SRC-04,SRC-07 @ac:AC-03 @nfr:NFR-11
@screen:03-Sources @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the Sources screen: add inputs and the source list
  As a product owner
  I want to drop in documents, transcripts, whiteboard photos and a repository and see each source's status
  So that all client input is in one place with its index status and a safe way to remove it

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: The four input tiles and the source list show
    When I open Sources
    Then I see "Requirement documents", "Meeting notes and transcripts", "Whiteboard photos" and "Code repository"
    And the list shows 6 sources and 214 items with type, status and who added each

  @positive
  Scenario: Statuses read Queued, Indexing, Ready and Failed with text
    When a source moves through indexing
    Then its tag reads "Queued", "Indexing", "Extracted" or "Failed" with text, not colour alone

  @negative
  Scenario: Removing asks for confirmation and states the effect
    When I choose the close icon on "Staffing_policy.docx"
    Then a dialog says "We take its 41 extracted items out of the next generation" with "Cancel" and "Remove"

  @negative
  Scenario: A file over the limit shows the error before upload
    When I drop a 150 MB file
    Then I see "File is over the 100 MB limit" and nothing uploads

  @affected
  Scenario: Removing a source shows Stale badges and updates the Overview
    When I confirm removal of "Staffing_policy.docx"
    Then the source leaves the list and the Overview open-items count increases

  @a11y
  Scenario: The screen passes accessibility checks
    When axe runs in dark and light
    Then there are no serious or critical violations and the dialog returns focus to the close icon
