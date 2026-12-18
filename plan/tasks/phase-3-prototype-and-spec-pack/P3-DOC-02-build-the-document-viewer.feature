# docs: 02-PRD.md § Spec Pack (item 4); 10-Screen-summaries.md § 07 · Spec Pack; ux-screens/states/07c-*.png
# paths: apps/web/src/features/spec-pack/DocViewer.tsx, apps/web/src/components/MarkdownView.tsx
# done: How to try it: open /p/<project>/spec-pack in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Open a version rendered or as source". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/spec-pack/DocViewer.tsx.
@task:P3-DOC-02 @phase:3 @module:documents @feature:compare-versions @area:frontend @size:M
@depends:P2-PD-02,P3-SPEC-06 @req:SP-04 @nfr:NFR-11
@screen:07-Spec-Pack @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the document viewer
  As a product owner
  I want to open any version of a document rendered or as Markdown
  So that I read what each version said

  Background:
    Given I am the product owner of "Trackonomy staffing"

  @positive
  Scenario: Open a version rendered or as source
    When I open "PRD r3"
    Then I see the rendered document and "Preview" and "Markdown" tabs switch the view

  @negative
  Scenario: A missing version shows Not found
    When I open a version id that does not exist
    Then I see the Not found page

  @negative
  Scenario: Rendering never runs script tags in Markdown
    Given the Markdown contains "<script>alert(1)</script>"
    When it is shown
    Then the text is shown escaped and no script runs

  @affected
  Scenario: The viewer shows the skill version and model used
    When I open "PRD r3"
    Then the footer shows "prd-writer v2" and the model

  @a11y
  Scenario: Headings form a navigable outline
    When axe runs on a long document
    Then there are no serious violations and headings are in order
