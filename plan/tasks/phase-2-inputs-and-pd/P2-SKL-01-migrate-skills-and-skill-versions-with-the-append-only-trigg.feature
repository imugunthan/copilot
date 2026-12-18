# docs: 03-Tables-and-fields.md § Admin (skills, skill_versions); schema.sql (skills_active_version_id_fk, skill_versions_append_only); 04-ADR-log.md § ADR-007
# paths: apps/api/migrations/versions/0007_skills.py, apps/api/app/models/skill.py, apps/api/tests/unit/models/test_skills.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check skills,skill_versions with psql (\d) and run pytest apps/api/tests/unit/models/test_skills.py.
@task:P2-SKL-01 @phase:2 @module:skills-seed @feature:configure-skills @area:data @size:S
@depends:P1-WS-01 @nfr:NFR-06
@table:skills,skill_versions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate skills and skill_versions with the append-only trigger
  As a tech lead
  I want the skill tables with the deferred active-version foreign key and a trigger that blocks edits to saved versions
  So that every output can name the exact skill version that made it

  @positive
  Scenario: A skill with its first version saves in one transaction
    When a skill "pd-discovery" and its version v1 are inserted with the deferred foreign key
    Then the transaction commits and "active_version_id" points to v1

  @negative
  Scenario: Editing instructions of a saved version is refused
    When I UPDATE "instructions_md" of "pd-discovery" v1
    Then the database raises "skill_versions rows are append-only"

  @negative
  Scenario: Temperature outside 0 to 1 is rejected
    When a version is inserted with temperature 1.4
    Then the CHECK constraint fails

  @affected
  Scenario: One skill per template type per workspace
    Given "Reckonsys" has a skill for template "human_pd"
    When a second skill for "human_pd" is inserted
    Then the unique (workspace_id, template_type) constraint fails
