# docs: 07-UX-references.md § Product components to build (Artifact renderers); ux-screens/states/08a-*.png, 08b-*.png; 07b-Best-practices-frontend.md § Performance
# paths: apps/web/src/features/artifacts/ViewerBar.tsx, apps/web/src/features/artifacts/renderers/OpenApi.tsx
# done: How to try it: open /p/<project>/artifacts in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Rendered and source views switch on the URL". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/artifacts/ViewerBar.tsx.
# note: Lazy-load renderers so the main bundle stays under 350 KB gzip.
@task:P4-ART-10 @phase:4 @module:artifacts @feature:generate-artifacts @area:frontend @size:M
@depends:P4-ART-09 @req:EA-02 @nfr:NFR-11
@screen:08-Engineering-artifacts @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the artifact viewer bar and the OpenAPI renderer
  As a tech lead
  I want to switch an artifact between rendered and source and see the OpenAPI as an endpoint list
  So that I can review a contract without leaving the app

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: Rendered and source views switch on the URL
    When I open "OpenAPI" and choose "Source"
    Then the URL has "?view=source" and the YAML shows

  @positive
  Scenario: The OpenAPI renderer groups operations by tag
    When I open "OpenAPI" rendered
    Then I see operations grouped by tag with method, path and operationId

  @negative
  Scenario: A broken document shows the parse error and the source view
    Given the OpenAPI content does not parse
    When I choose "Rendered"
    Then I see the error and the source is still shown

  @affected
  Scenario: The renderer chunk loads only when opened
    When I open Engineering artifacts
    Then the OpenAPI renderer chunk is not downloaded until I open that artifact

  @a11y
  Scenario: The endpoint list is keyboard operable
    When I tab through operations
    Then each has an accessible name and axe passes
