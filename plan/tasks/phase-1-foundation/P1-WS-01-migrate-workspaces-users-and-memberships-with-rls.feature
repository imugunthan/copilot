# docs: 03-Tables-and-fields.md § Tenancy and people (workspaces, users, memberships); schema.sql (workspaces_self policy, memberships_tenant)
# paths: apps/api/migrations/versions/0002_tenancy.py, apps/api/app/models/workspace.py, apps/api/app/models/user.py, apps/api/app/models/membership.py, apps/api/tests/unit/models/test_tenancy.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check workspaces,users,memberships with psql (\d) and run pytest apps/api/tests/unit/models/test_tenancy.py.
@task:P1-WS-01 @phase:1 @module:workspaces @feature:workspace-admin @area:data @size:M
@depends:P0-DEV-03,P1-PLAT-02 @nfr:NFR-01
@table:workspaces,users,memberships @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate workspaces, users and memberships with RLS
  As a tech lead
  I want the tenant root tables with their constraints and policies in one reviewed migration
  So that every later table can reference a workspace and a user

  @positive
  Scenario: The migration creates the three tables and the enums
    When I run "alembic upgrade head"
    Then "workspaces", "users" and "memberships" exist
    And the enum "workspace_role" has "admin" and "member"

  @negative
  Scenario: A slug outside the pattern is rejected
    When a workspace is inserted with the slug "Reckonsys Ltd"
    Then the CHECK on "^[a-z0-9-]{2,40}$" fails

  @negative
  Scenario: A second membership for the same user is rejected
    Given a membership of "mugunthan@reckonsys.com" in "Reckonsys"
    When the same pair is inserted again
    Then the unique constraint on (workspace_id, user_id) fails

  @affected
  Scenario: RLS hides other workspaces' memberships
    Given memberships exist in "Reckonsys" and "Acme"
    When I query memberships with app.workspace_id set to "Reckonsys"
    Then only the "Reckonsys" rows are visible
    And the downgrade drops the tables cleanly
