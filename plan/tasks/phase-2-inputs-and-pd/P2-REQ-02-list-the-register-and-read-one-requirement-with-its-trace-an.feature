# docs: 02-PRD.md § Product Definition (item 4), AC-05; 01-OpenAPI-spec.md § Requirements; 10-Screen-summaries.md § 05 · Requirement detail
# paths: apps/api/app/routers/requirements.py, apps/api/app/services/requirements.py, apps/api/app/schemas/requirements.py, apps/api/tests/unit/requirements/, apps/api/tests/integration/test_requirements.py
# done: How to try it: on the compose stack, call listRequirements,getRequirement from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "AC-05: a requirement shows at least one source or answer". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/requirements/.
@task:P2-REQ-02 @phase:2 @module:requirements @feature:review-and-approve-pd @area:backend @size:M
@depends:P2-REQ-01,P2-PD-05 @req:PD-03 @ac:AC-05
@api:listRequirements,getRequirement @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List the register and read one requirement with its trace and history
  As a product owner
  I want to list the requirement register and open one requirement with its source passages, chat answers and status history
  So that every requirement shows where it came from

  @positive
  Scenario: AC-05: a requirement shows at least one source or answer
    Given a generated PD
    When I GET /v1/projects/{id}/requirements/PD-REQ-014
    Then it has "sources" including "RFP p.12" and a chat answer "Discovery call 14:22"

  @positive
  Scenario: The register pages by cursor and filters by module and priority
    When I GET /v1/projects/{id}/requirements?limit=50 and then the next cursor
    Then 98 requirements arrive in two pages in register order

  @negative
  Scenario: An unknown code is a 404
    When I GET requirement "PD-REQ-999"
    Then the status is 404

  @negative
  Scenario: A project of another workspace is a 404
    When a member of "Acme" lists the register
    Then the status is 404

  @affected
  Scenario: The detail includes downstream links and status history
    When I GET "PD-REQ-014"
    Then it lists UX-006, FR-031, API-07, ADR-004, TASK-118, TEST-052 when linked and the history "Created candidate r5"

  @integration
  Scenario: Read the register on the compose stack
    When I list and open a requirement after a generation
    Then the responses match the "Requirement" schema
