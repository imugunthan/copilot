# docs: 01-OpenAPI-spec.md § Workspaces; 15-Authentication.md § Authorisation; 03-Tables-and-fields.md (workspaces)
# paths: apps/api/app/routers/workspaces.py, apps/api/app/services/workspaces.py, apps/api/app/schemas/workspaces.py, apps/api/tests/unit/workspaces/, apps/api/tests/integration/test_workspaces.py
# done: How to try it: on the compose stack, call getWorkspace,updateWorkspace from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "An admin renames the workspace". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/workspaces/.
@task:P1-WS-02 @phase:1 @module:workspaces @feature:workspace-admin @area:backend @size:S
@depends:P1-WS-01,P1-AUTH-05 @nfr:NFR-04
@api:getWorkspace,updateWorkspace @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Get and rename a workspace
  As a workspace admin
  I want to read my workspace and rename it
  So that the workspace name and slug in the sidebar and URLs stay correct

  @positive
  Scenario: An admin renames the workspace
    Given I am the workspace admin of "Reckonsys"
    When I PATCH /v1/workspaces/{id} with the name "Reckonsys Engineering"
    Then the status is 200 and the name is "Reckonsys Engineering"

  @negative
  Scenario: A non-admin member cannot rename
    Given I am a member of "Reckonsys" without the admin role
    When I PATCH the workspace name
    Then the status is 403

  @negative
  Scenario: An empty name is a 422
    When I PATCH the workspace with the name ""
    Then the status is 422 and "errors[]" names "name"

  @affected
  Scenario: The sidebar and memberships show the new name
    When the workspace is renamed
    Then GET /v1/me lists the membership with the new workspace name and the same slug

  @integration
  Scenario: Read and rename through the real API
    Given I am signed in as the workspace admin
    When I GET and then PATCH /v1/workspaces/{id} on the compose stack
    Then both calls match the "Workspace" schema
