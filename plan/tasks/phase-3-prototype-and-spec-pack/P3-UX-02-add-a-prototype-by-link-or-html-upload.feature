# docs: 02-PRD.md § UX Prototype (items 1, 2); 01-OpenAPI-spec.md § Prototype (addPrototype); 03-TDD.md § Security and tenancy (Prototype sandbox)
# paths: apps/api/app/routers/prototypes.py, apps/api/app/services/prototypes.py, apps/api/tests/unit/prototypes/, apps/api/tests/integration/test_prototype_add.py
# done: How to try it: on the compose stack, call addPrototype from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A link prototype is stored and its screens extraction starts". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/prototypes/.
# note: Sandbox rendering is in P3-UX-04; this task stores the file under a prefix served only from the sandbox origin.
@task:P3-UX-02 @phase:3 @module:prototype @feature:review-prototype @area:backend @size:M
@depends:P3-UX-01,P2-SRC-02,P1-AUTH-05 @req:UX-01,UX-02 @ac:AC-07 @nfr:NFR-10
@api:addPrototype @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Add a prototype by link or HTML upload
  As a product owner
  I want to add a prototype by URL or by uploading an HTML file
  So that the team can review the design inside the app

  @positive
  Scenario: A link prototype is stored and its screens extraction starts
    When I POST /v1/projects/{id}/prototype with kind "link" and url "https://prototype.trackonomy.example/staffing"
    Then the status is 202 and the prototype is stored as the active one

  @positive
  Scenario: An uploaded HTML file is stored under the prototypes prefix
    When I POST kind "upload" with a ticket for "Engineering-CoPilot-Prototype.html"
    Then the object key starts with "ws/<workspace id>/prototypes/"

  @negative
  Scenario: A non-https URL is a 422
    When I POST kind "link" with "http://localhost:3000"
    Then the status is 422

  @negative
  Scenario: A reviewer cannot add a prototype
    Given I am a "reviewer"
    When I add a prototype
    Then the status is 403

  @affected
  Scenario: Adding a new prototype supersedes the old one and flags the Spec Pack
    Given an approved Spec Pack r3
    When I add a new prototype
    Then the old prototype is inactive and the Overview shows "UX review impacted"

  @integration
  Scenario: Add through the real API
    When I add an upload on the compose stack
    Then GET /v1/projects/{id}/prototype returns it
