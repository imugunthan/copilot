# docs: 15-Authentication.md § Authorisation, § Agent tokens; 03-TDD.md § Security and tenancy (Authorisation); 05-Codebase-structure.md § Backend (deps.py)
# paths: apps/api/app/deps.py, apps/api/tests/unit/test_route_authorisation.py
# done: Security-sensitive: reviewed by the tech lead
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_route_authorisation.py and read the first scenario: "require_project_role accepts the listed roles". Its effect shows in the tasks that build on it.
@task:P1-AUTH-05 @phase:1 @module:auth @feature:sign-in @area:backend @size:M
@depends:P1-AUTH-01,P1-PROJ-01 @nfr:NFR-04
@skills:fastapi-endpoint,rls-and-tenancy,pytest-cases
Feature: Add role dependencies and the every-route-has-a-rule test
  As a tech lead
  I want one dependency per rule (admin, project role, agent token) and a test that every non-public route declares one
  So that no route ships without an authorisation decision

  @positive
  Scenario: require_project_role accepts the listed roles
    Given I am the "tech_lead" of "Trackonomy staffing"
    When a route requires {"tech_lead"}
    Then the request is allowed

  @negative
  Scenario: A reviewer is refused on a tech-lead route
    Given I am a "reviewer"
    When the route requires {"tech_lead"}
    Then the status is 403

  @negative
  Scenario: A non-public route without a dependency fails the suite
    Given a router adds an operation with no authorisation dependency
    When "test_route_authorisation" runs
    Then it fails and names the operationId

  @affected
  Scenario: Workspace admins can act as product owners in any project
    Given I am workspace admin of "Reckonsys" and not a project member
    When I call a product-owner action on "Trackonomy staffing"
    Then it is allowed and the audit event records the admin as actor
