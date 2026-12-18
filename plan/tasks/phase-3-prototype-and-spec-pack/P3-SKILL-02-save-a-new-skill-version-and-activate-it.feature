# docs: 01-OpenAPI-spec.md § Skills (createSkillVersion); 04-ADR-log.md § ADR-007; schema.sql (skill_versions_append_only)
# paths: apps/api/app/routers/skills.py, apps/api/app/services/skill_versions.py, apps/api/tests/unit/skills/test_versions.py, apps/api/tests/integration/test_skill_versions.py
# done: How to try it: on the compose stack, call createSkillVersion from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Saving creates v4 and makes it active". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/skills/test_versions.py.
@task:P3-SKILL-02 @phase:3 @module:skills @feature:configure-skills @area:backend @size:M
@depends:P3-SKILL-01,P1-AUDIT-02 @req:SK-01 @nfr:NFR-06
@api:createSkillVersion @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Save a new skill version and activate it
  As a workspace admin
  I want to save edited instructions as a new version and activate it
  So that old outputs still name the version that made them

  @positive
  Scenario: Saving creates v4 and makes it active
    Given "pd-discovery" is at v3
    When I POST a new version with changed instructions
    Then v4 is created, v4 is active and v3 is unchanged

  @negative
  Scenario: A temperature of 1.5 is a 422
    When I POST a version with temperature 1.5
    Then the status is 422 naming "temperature"

  @negative
  Scenario: Empty instructions are a 422
    When I POST a version with empty instructions
    Then the status is 422

  @affected
  Scenario: Earlier outputs keep naming the old version
    When v4 is activated
    Then "PD r5" still shows "pd-writer v3" and an audit event "skill.version_created" exists

  @integration
  Scenario: Save a version on the compose stack
    When I save a version
    Then GET /v1/skills/{id} lists v4 first
