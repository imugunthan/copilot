# docs: 03-TDD.md § Security and tenancy (Tenant isolation); 07a-Best-practices-backend.md § Design (one transaction per request), § Data access; rls-and-tenancy SKILL
# paths: apps/api/app/db.py, apps/api/app/deps.py, apps/api/tests/unit/test_db_session.py, apps/api/tests/factories.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_db_session.py and read the first scenario: "The workspace is set at the start of each transaction". Its effect shows in the tasks that build on it.
# note: The session reads the workspace from the verified token claim "ws" (P1-AUTH-01). Until then tests inject the claim.
@task:P1-PLAT-02 @phase:1 @module:platform @feature:platform @area:backend @size:M
@depends:P0-DEV-03,P1-PLAT-01 @nfr:NFR-01
@skills:rls-and-tenancy,sqlalchemy-model-and-migration,pytest-cases
Feature: Open one transaction per request with SET LOCAL app.workspace_id
  As a tech lead
  I want an async database session that sets the workspace on every transaction from the token
  So that Postgres row-level security is the tenant guard for every query

  @positive
  Scenario: The workspace is set at the start of each transaction
    Given a token for workspace "Reckonsys"
    When a request opens its database session
    Then "SET LOCAL app.workspace_id" is issued with the "Reckonsys" id before any query

  @negative
  Scenario: A workspace id in the body or path is never used
    Given a signed-in member of "Reckonsys"
    When the request body carries the workspace id of "Acme"
    Then queries still run under the "Reckonsys" id from the token

  @negative
  Scenario: A query without the setting fails closed
    Given a connection that never ran SET LOCAL
    When "SELECT * FROM projects" runs as "copilot_app"
    Then the database raises an error and returns no rows

  @affected
  Scenario: Services never commit on their own
    Given a service function that writes a row
    When the request ends with an error after the write
    Then the row is rolled back with the request transaction
