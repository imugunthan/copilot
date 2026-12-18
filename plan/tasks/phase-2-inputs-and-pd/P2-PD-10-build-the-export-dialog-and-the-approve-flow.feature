# docs: 02-PRD.md § Product Definition (items 5, 6); 07-UX-references.md § Interaction rules (Confirmation); ux-screens/states/04b-PD-export-dialog.png
# paths: apps/web/src/features/pd/ExportDialog.tsx, apps/web/src/features/pd/ApproveDialog.tsx
# done: How to try it: open /p/<project>/pd in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "AC-06: export by capability as DOCX downloads a zip". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/pd/ExportDialog.tsx.
# note: Dialog fields follow the PRD (scope and Markdown, DOCX, PDF) until OP-15 is decided; the prototype shows Register format Markdown or JSON.
@task:P2-PD-10 @phase:2 @module:product-definition @feature:export-pd @area:frontend @size:M
@depends:P2-PD-09,P2-PD-06,P2-PD-07 @req:PD-05,PD-06 @ac:AC-06 @nfr:NFR-11
@screen:04-Product-definition @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the export dialog and the approve flow
  As a product owner
  I want an export dialog for scope and format and a confirmation dialog before I approve r5
  So that I know exactly what I download and what approval locks

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: AC-06: export by capability as DOCX downloads a zip
    When I open "Export", choose "By capability" and "DOCX" and choose "Download"
    Then the job runs, a toast links the result and a zip of 6 DOCX files downloads

  @positive
  Scenario: Approve states the effect before it locks
    When I choose "Approve r5"
    Then a dialog says r5 locks, r4 becomes Superseded and "UX Prototype" and "Spec Pack" open

  @negative
  Scenario: A failed export shows the problem and offers Retry
    Given the export job fails
    When it ends
    Then a toast shows the problem title and the dialog can be reopened

  @negative
  Scenario: Only the product owner sees an enabled Approve
    Given I am a "tech_lead"
    When I open Product definition
    Then "Approve r5" is disabled with "Only the product owner approves the PD"

  @affected
  Scenario: After approval the chips, Overview and sidebar update
    When I approve r5
    Then the chip reads "r5 approved", the Overview stage moves on and the "12" badge on the sidebar drops

  @a11y
  Scenario: Both dialogs trap focus and return it
    When I close either dialog with Escape
    Then focus returns to its trigger
