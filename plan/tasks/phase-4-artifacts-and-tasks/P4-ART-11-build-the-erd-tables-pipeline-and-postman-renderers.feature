# docs: 07-UX-references.md § Product components to build; ux-screens/states/08e-*.png, 08j-*.png, 08l-*.png, 08m-*.png
# paths: apps/web/src/features/artifacts/renderers/
# done: How to try it: open /p/<project>/artifacts in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "The ERD renders tables and relations". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/artifacts/renderers/.
# note: The prototype examples show the Trackonomy product data. The Co-Pilot's own artifacts will show the Co-Pilot (OP-22).
@task:P4-ART-11 @phase:4 @module:artifacts @feature:generate-artifacts @area:frontend @size:M
@depends:P4-ART-10 @req:EA-02 @nfr:NFR-11
@screen:08-Engineering-artifacts @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the ERD, tables, pipeline and Postman renderers
  As a tech lead
  I want the ERD as a diagram, tables as a field list, the CI pipeline as steps and the Postman collection as requests
  So that each artifact is readable in the form people expect

  Background:
    Given I am the tech lead of "Trackonomy staffing" with Spec Pack r3 published

  @positive
  Scenario: The ERD renders tables and relations
    When I open "ERD" rendered
    Then I see boxes for tables such as "projects" and "tasks" with relation lines

  @positive
  Scenario: The tables renderer lists fields with types and keys
    When I open "Tables and fields"
    Then each table lists columns with type and "PK" or "FK" marks

  @negative
  Scenario: An unknown artifact kind falls back to the source view
    When I open an artifact with no renderer
    Then the source view shows with the note "No preview for this kind"

  @affected
  Scenario: Large diagrams do not block the page
    Given an ERD with 32 tables
    When it renders
    Then the page stays responsive and zoom works with the keyboard

  @a11y
  Scenario: Diagrams have a text alternative
    When axe runs
    Then each diagram has an accessible name and a table listing
