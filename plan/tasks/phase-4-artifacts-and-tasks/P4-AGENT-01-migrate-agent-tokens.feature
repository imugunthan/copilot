# docs: 03-Tables-and-fields.md § Admin (agent_tokens); 15-Authentication.md § Agent tokens; schema.sql (agent_tokens_tenant)
# paths: apps/api/migrations/versions/0018_agent_tokens.py, apps/api/app/models/agent_token.py, apps/api/tests/unit/models/test_agent_tokens.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check agent_tokens with psql (\d) and run pytest apps/api/tests/unit/models/test_agent_tokens.py.
# note: Token lifetime is 30 days in the TDD and up to 90 days in the schema and auth doc (OP-24). Build the schema limit with a configurable default.
@task:P4-AGENT-01 @phase:4 @module:agent @feature:run-coding-agent @area:data @size:S
@depends:P1-WS-01 @nfr:NFR-04
@table:agent_tokens @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate agent_tokens
  As a workspace admin
  I want a table for agent tokens that stores only the hash, scope and expiry
  So that a token is never stored in a form that can be read back

  @positive
  Scenario: A token stores a hash, prefix, project and expiry
    When a token for project "Trackonomy staffing" with prefix "cpt_ab12" and expiry 30 days is inserted
    Then the row exists and no plain value column exists

  @negative
  Scenario: A token without an expiry is rejected
    When a token is inserted with no "expires_at"
    Then the NOT NULL constraint fails

  @negative
  Scenario: An expiry beyond 90 days is rejected
    When a token is inserted with an expiry of 120 days
    Then the CHECK constraint fails

  @affected
  Scenario: Revoking sets revoked_at and keeps the row
    When a token is revoked
    Then "revoked_at" is set and the row remains for the audit trail
