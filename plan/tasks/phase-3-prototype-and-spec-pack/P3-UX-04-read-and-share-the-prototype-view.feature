# docs: 02-PRD.md § UX Prototype (item 4); 01-OpenAPI-spec.md § Prototype; 03-TDD.md (prototype share route)
# paths: apps/api/app/routers/prototypes.py, apps/api/app/services/prototype_share.py, apps/api/tests/unit/prototypes/test_share.py, apps/api/tests/integration/test_prototype_share.py
# done: How to try it: on the compose stack, call getPrototype,sharePrototype from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Sharing a view creates a project-members-only link". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/prototypes/test_share.py.
# note: The TDD names GET /prototype/{id}/share; the contract has POST /projects/{id}/prototype/share. Build the contract (OP-19).
@task:P3-UX-04 @phase:3 @module:prototype @feature:review-prototype @area:backend @size:M
@depends:P3-UX-02,P1-AUDIT-02 @req:UX-04 @nfr:NFR-10
@api:getPrototype,sharePrototype @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read and share the prototype view
  As a product owner
  I want to read the active prototype and send a view link to project members
  So that reviewers can open the design without a separate tool

  @positive
  Scenario: Sharing a view creates a project-members-only link
    When I POST /v1/projects/{id}/prototype/share with audience "project_members"
    Then the status is 200 with a "url" that works only for signed-in members of the project

  @negative
  Scenario: A share link does not work for a non-member
    Given a member of "Acme" opens the link
    Then the status is 404

  @negative
  Scenario: A project without a prototype is a 404
    When I GET /v1/projects/{id}/prototype before adding one
    Then the status is 404

  @affected
  Scenario: Sharing is audited
    When I share a view
    Then an audit event "prototype.shared" exists with the audience

  @integration
  Scenario: Share on the compose stack
    When I add a prototype and share it
    Then the link opens for a second project member
