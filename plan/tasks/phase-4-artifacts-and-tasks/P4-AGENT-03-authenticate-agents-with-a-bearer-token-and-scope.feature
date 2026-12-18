# docs: 15-Authentication.md § Agent tokens; 03-TDD.md § Security and tenancy (Authorisation)
# paths: apps/api/app/auth/agent.py, apps/api/tests/unit/auth/test_agent_auth.py, apps/api/tests/integration/test_agent_scope.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/auth/test_agent_auth.py and read the first scenario: "A valid token reaches the bundle endpoint of its project". Its effect shows in the tasks that build on it.
@task:P4-AGENT-03 @phase:4 @module:agent @feature:run-coding-agent @area:backend @size:M
@depends:P4-AGENT-02 @nfr:NFR-04,NFR-05
@skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Authenticate agents with a bearer token and scope
  As a coding agent
  I want my bearer token accepted only for the task endpoints of my project
  So that a leaked token cannot read other projects or the admin area

  @positive
  Scenario: A valid token reaches the bundle endpoint of its project
    Given a token for "Trackonomy staffing"
    When I call the bundle endpoint for "TASK-211"
    Then the status is 200

  @negative
  Scenario: An expired or revoked token is a 401
    Given the token expired yesterday
    When I call the bundle endpoint
    Then the status is 401

  @negative
  Scenario: A token cannot call user endpoints or another project
    When I call GET /v1/projects or the bundle of an "Acme" task
    Then the status is 403 and 404

  @affected
  Scenario: The RLS context is the token's workspace
    When the agent calls an endpoint
    Then the database session runs with the token's workspace id
