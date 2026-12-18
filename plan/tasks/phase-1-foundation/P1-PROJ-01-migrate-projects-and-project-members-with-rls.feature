# docs: 03-Tables-and-fields.md § Projects; schema.sql (projects_tenant, project_members_tenant)
# paths: apps/api/migrations/versions/0003_projects.py, apps/api/app/models/project.py, apps/api/tests/unit/models/test_projects.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check projects,project_members with psql (\d) and run pytest apps/api/tests/unit/models/test_projects.py.
@task:P1-PROJ-01 @phase:1 @module:projects @feature:manage-projects @area:data @size:S
@depends:P1-WS-01 @nfr:NFR-01
@table:projects,project_members @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate projects and project members with RLS
  As a tech lead
  I want the project tables with stage and role enums and tenant policies
  So that projects and their roles can be created and checked by the API

  @positive
  Scenario: The tables and enums exist after upgrade
    When I run "alembic upgrade head"
    Then "projects" and "project_members" exist
    And "project_stage" lists "sources" to "validation" in order
    And "project_role" has "product_owner", "tech_lead", "engineer" and "reviewer"

  @negative
  Scenario: Duplicate project names in one workspace are rejected
    Given the project "Trackonomy staffing" exists in "Reckonsys"
    When another project with the same name is inserted
    Then the unique (workspace_id, name) constraint fails

  @negative
  Scenario: A user cannot hold two roles in one project
    Given Mugunthan C is "product_owner" of "Trackonomy staffing"
    When Mugunthan C is inserted again as "reviewer"
    Then the unique (project_id, user_id) constraint fails

  @affected
  Scenario: Deleting a project cascades only inside that project
    Given two projects with members
    When one project row is deleted
    Then its members are deleted and the other project is untouched
