# docs: 02-PRD.md § Projects and Overview (items 1, 2); 01-OpenAPI-spec.md § Projects; 03-Tables-and-fields.md (projects)
# paths: apps/api/app/routers/projects.py, apps/api/app/services/projects.py, apps/api/app/schemas/projects.py, apps/api/tests/unit/projects/, apps/api/tests/integration/test_projects.py
# done: How to try it: on the compose stack, call listProjects,createProject,getProject from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Creating a project starts it at the Sources stage". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/projects/.
@task:P1-PROJ-02 @phase:1 @module:projects @feature:manage-projects @area:backend @size:M
@depends:P1-PROJ-01,P1-AUTH-05,P1-AUDIT-02 @nfr:NFR-01
@api:listProjects,createProject,getProject @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List, create and read projects
  As a product owner
  I want to create a project with a client, a product owner and a tech lead and see it in the workspace list
  So that a client engagement starts at the Sources stage with the right people named

  @positive
  Scenario: Creating a project starts it at the Sources stage
    When I POST /v1/projects with name "Field service scheduling", client "Trackonomy" and a tech lead
    Then the status is 201 and "stage" is "sources"
    And the creator is its product owner

  @negative
  Scenario Outline: Invalid input is a 422 per field
    When I POST /v1/projects with <field> set to <value>
    Then the status is 422 and "errors[]" names <field>

    Examples:
      | field   | value                |
      | name    | ""                   |
      | name    | 121 characters       |
      | client  | ""                   |

  @negative
  Scenario: A project from another workspace is a 404
    Given the project "Trackonomy staffing" belongs to "Reckonsys"
    When a member of "Acme" GETs it
    Then the status is 404 and the body is the same as for an unknown id

  @affected
  Scenario: The list shows revision, open questions and open change requests
    Given "Trackonomy staffing" has PD r4, Spec Pack r3, 7 open questions and 3 open change requests
    When I GET /v1/projects
    Then its row shows "r4", "r3", 7 and 3

  @integration
  Scenario: Create and list through the real API
    When I create "Vendor onboarding portal" and list projects on the compose stack
    Then the new project is in the first page with "pageInfo.nextCursor" null
