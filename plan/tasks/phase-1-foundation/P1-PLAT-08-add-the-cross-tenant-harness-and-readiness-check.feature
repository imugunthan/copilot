# docs: 03-TDD.md § Security and tenancy; 16-Test-strategy.md § Integration tests; rls-and-tenancy SKILL (Tests)
# paths: apps/api/tests/integration/test_cross_tenant.py, apps/api/tests/integration/conftest.py, apps/api/app/tools/check_rls.py
# done: How to try it: run the suite yourself: apps/api/tests/integration/test_cross_tenant.py (journeys: npx playwright test apps/api/tests/integration/test_cross_tenant.py against the compose stack). It must pass for the phase gate.
# note: The harness reads operations from api/openapi.yaml and skips those with no router yet; each later task adds its operation fixture.
@task:P1-PLAT-08 @phase:1 @module:platform @feature:platform @area:test @size:M
@depends:P1-PLAT-02,P1-AUTH-05 @nfr:NFR-01
@skills:rls-and-tenancy,pytest-cases
Feature: Add the cross-tenant harness and readiness check
  As a tech lead
  I want one integration test that calls every operation in openapi.yaml with a session from another workspace
  So that a missed RLS policy or a leaked ID fails CI before it ships

  @positive
  Scenario: Every implemented operation answers 404 for another workspace
    Given workspaces "Reckonsys" and "Acme" each with a project
    When a member of "Acme" calls each implemented operation with the "Reckonsys" project id
    Then every response status is 404

  @negative
  Scenario: Admin-only routes answer 403 for a non-admin of the same workspace
    Given a workspace member who is not an admin
    When they call GET /v1/llm-providers
    Then the response status is 403

  @negative
  Scenario: An operation without a fixture fails the suite
    Given the router implements "listSources" but no fixture exists
    When the harness runs
    Then it fails and names "listSources"

  @affected
  Scenario: The check_rls tool and the harness agree
    When a new tenant table is added without a policy
    Then "check_rls" fails in the migrations job
    And the harness reports rows visible across workspaces
