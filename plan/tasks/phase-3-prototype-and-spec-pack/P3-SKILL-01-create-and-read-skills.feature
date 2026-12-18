# docs: 02-PRD.md § Skills; 01-OpenAPI-spec.md § Skills; 03-Tables-and-fields.md (skills)
# paths: apps/api/app/routers/skills.py, apps/api/app/services/skills.py, apps/api/app/schemas/skills.py, apps/api/tests/unit/skills/, apps/api/tests/integration/test_skills.py
# done: How to try it: on the compose stack, call listSkills,getSkill,createSkill from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The list shows each skill with its active version". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/skills/.
@task:P3-SKILL-01 @phase:3 @module:skills @feature:configure-skills @area:backend @size:M
@depends:P2-SKL-01,P1-AUTH-05 @req:SK-01 @nfr:NFR-06
@api:listSkills,getSkill,createSkill @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Create and read skills
  As a workspace admin
  I want to list skills, open one with its version history and create a new skill
  So that each document template has its own versioned skill

  @positive
  Scenario: The list shows each skill with its active version
    When I GET /v1/skills
    Then each item has "name", "templateType", "activeVersion" and "status"

  @positive
  Scenario: Creating a skill makes version 1
    When I POST /v1/skills with template "prd" and instructions
    Then the status is 201 and the skill has version 1 active

  @negative
  Scenario: A second skill for the same template is a 409
    Given a skill for "prd" exists
    When I create another for "prd"
    Then the status is 409

  @negative
  Scenario: Only the workspace admin creates skills
    Given I am an "engineer"
    When I POST /v1/skills
    Then the status is 403

  @affected
  Scenario: Skills of other workspaces are not listed
    When a member of "Acme" lists skills
    Then none of "Reckonsys" skills appear

  @integration
  Scenario: Create and read on the compose stack
    When I create and open a skill
    Then the body matches the "Skill" schema
