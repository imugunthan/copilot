# docs: 01-OpenAPI-spec.md § Auth (switchWorkspace, getMe); 15-Authentication.md § Tokens and cookies (Workspace switch); 08-Data-hierarchy.md § Alignment with the prototype
# paths: apps/api/app/routers/auth.py, apps/api/app/services/sessions.py, apps/api/tests/unit/auth/test_me.py, apps/api/tests/integration/test_switch_workspace.py
# done: How to try it: on the compose stack, call getMe,switchWorkspace from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Me lists memberships with workspace slugs". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/auth/test_me.py.
@task:P1-AUTH-04 @phase:1 @module:auth @feature:sign-in @area:backend @size:S
@depends:P1-AUTH-01,P1-WS-01 @nfr:NFR-04
@api:getMe,switchWorkspace @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Return the current user and switch workspace
  As a tech lead
  I want to see who I am and switch between the workspaces I belong to
  So that the /w/<slug> URLs and role checks follow the workspace I chose

  @positive
  Scenario: Me lists memberships with workspace slugs
    When I GET /v1/me
    Then the "Session" has my user and each membership with "workspaceSlug" and role

  @positive
  Scenario: Switching issues a token for the other workspace
    Given I belong to "Reckonsys" and "Acme"
    When I POST /v1/auth/switch-workspace with the "Acme" id
    Then the new access token has the "ws" claim of "Acme"

  @negative
  Scenario: A workspace I do not belong to is refused
    When I switch to a workspace without a membership
    Then the status is 403 when the workspace exists and 404 when it does not
    And the token is unchanged

  @affected
  Scenario: After switching, project lists show only that workspace
    When I switch to "Acme" and GET /v1/projects
    Then no "Reckonsys" project appears

  @integration
  Scenario: Switch on the compose stack
    When I sign in, switch workspace and call GET /v1/me
    Then the "ws" claim and memberships agree
