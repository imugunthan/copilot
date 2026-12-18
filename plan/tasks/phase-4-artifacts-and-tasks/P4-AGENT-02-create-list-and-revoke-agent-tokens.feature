# docs: 15-Authentication.md § Agent tokens; 01-OpenAPI-spec.md § Agent tokens; 03-TDD.md § Security and tenancy
# paths: apps/api/app/routers/agent_tokens.py, apps/api/app/services/agent_tokens.py, apps/api/tests/unit/agent_tokens/, apps/api/tests/integration/test_agent_tokens.py
# done: How to try it: on the compose stack, call listAgentTokens,createAgentToken,revokeAgentToken from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Creating shows the token once". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/agent_tokens/.
# note: No UI screen for agent tokens exists in the 13 boards (OP-25). Admin creates them by API or the CLI until a screen is designed.
@task:P4-AGENT-02 @phase:4 @module:agent @feature:run-coding-agent @area:backend @size:M
@depends:P4-AGENT-01,P1-AUTH-05,P1-AUDIT-02 @nfr:NFR-04
@api:listAgentTokens,createAgentToken,revokeAgentToken @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Create, list and revoke agent tokens
  As a workspace admin
  I want to create a token scoped to one project, see the list and revoke one
  So that a coding agent can pull tasks and nothing else

  @positive
  Scenario: Creating shows the token once
    When I POST /v1/agent-tokens for "Trackonomy staffing"
    Then the status is 201 and "token" is shown once, and a later list shows only the prefix

  @positive
  Scenario: Revoking stops the token
    When I DELETE the token
    Then the status is 204 and using it returns 401

  @negative
  Scenario: A non-admin cannot create a token
    Given I am an "engineer"
    When I POST a token
    Then the status is 403

  @negative
  Scenario: A token for a project of another workspace is a 404
    When I create a token for an "Acme" project
    Then the status is 404

  @affected
  Scenario: Creating and revoking are audited without the token
    When I create and revoke
    Then audit events "agent_token.created" and "agent_token.revoked" exist and none contain the token

  @integration
  Scenario: Create and use on the compose stack
    When I create a token and call the bundle endpoint
    Then it works until I revoke it
