# docs: 03-Tables-and-fields.md § Rules for every table; schema.sql (header, functions); sqlalchemy-model-and-migration SKILL § Migration
# paths: apps/api/alembic.ini, apps/api/migrations/env.py, apps/api/migrations/versions/0001_baseline.py, apps/api/migrations/templates/rls.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check the tables with psql (\d) and run pytest apps/api/alembic.ini.
# note: Open point OP-04: pg_uuidv7 is not in RDS or the pgvector image. The baseline must define uuidv7() through the chosen route once decided.
@task:P0-DEV-03 @phase:0 @module:dev-env @feature:platform @area:data @size:S
@depends:P0-REPO-03 @nfr:NFR-01
@skills:sqlalchemy-model-and-migration,rls-and-tenancy
Feature: Create the empty Alembic baseline with the three extensions
  As a tech lead
  I want an Alembic baseline that enables vector, citext and uuidv7 and rolls back cleanly
  So that every later migration stacks on a revision that upgrades and downgrades

  @positive
  Scenario: The baseline upgrades on an empty database
    Given an empty PostgreSQL 16 database with pgvector
    When I run "alembic upgrade head"
    Then the extensions "vector" and "citext" exist
    And "uuidv7()" returns a time-ordered uuid
    And the functions "touch_updated_at" and "forbid_update" exist

  @positive
  Scenario: Upgrade, downgrade, upgrade passes
    When I run "alembic upgrade head", "alembic downgrade base" and "alembic upgrade head"
    Then all three commands succeed

  @negative
  Scenario: The RLS template refuses a table without workspace_id
    When the RLS helper is applied to a table with no "workspace_id" column
    Then the migration raises an error naming the table

  @affected
  Scenario: The app role does not own the tables
    When I connect as "copilot_app"
    Then "SELECT current_setting('app.workspace_id')" without a prior SET LOCAL raises an error
    And the role cannot create tables
