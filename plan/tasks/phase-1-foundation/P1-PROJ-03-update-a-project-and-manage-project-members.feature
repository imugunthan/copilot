# docs: 01-OpenAPI-spec.md § Projects; 15-Authentication.md § Authorisation (Product owner, Tech lead, Reviewer); 01-Product-Definition.md § Users and roles
# paths: apps/api/app/routers/projects.py, apps/api/app/services/project_members.py, apps/api/tests/unit/projects/, apps/api/tests/integration/test_project_members.py
# done: How to try it: on the compose stack, call updateProject,listProjectMembers,setProjectMember from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A product owner sets a tech lead". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/projects/.
@task:P1-PROJ-03 @phase:1 @module:projects @feature:manage-projects @area:backend @size:M
@depends:P1-PROJ-02 @nfr:NFR-04
@api:updateProject,listProjectMembers,setProjectMember @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Update a project and manage project members
  As a product owner
  I want to rename my project and set who is tech lead, engineer or reviewer
  So that roles decide who can approve each document

  @positive
  Scenario: A product owner sets a tech lead
    When I PUT /v1/projects/{id}/members/{userId} with role "tech_lead"
    Then the status is 200 and the member list shows "tech_lead" for that user

  @negative
  Scenario: A reviewer cannot change roles
    Given I am a "reviewer" on "Trackonomy staffing"
    When I PUT a project member
    Then the status is 403

  @negative
  Scenario: A user outside the workspace is a 404
    When I PUT a member whose user id belongs to no membership of "Reckonsys"
    Then the status is 404

  @affected
  Scenario: The new role gates later actions
    Given a user becomes "tech_lead"
    Then the "require_project_role" check for Spec Pack actions accepts them
    And a user demoted to "reviewer" can no longer start a Spec Pack session

  @integration
  Scenario: Roles through the real API
    When I update the project and set three members on the compose stack
    Then GET /v1/projects/{id}/members lists all three roles
