# docs: 02-PRD.md § Sources (item 3); 01-OpenAPI-spec.md § Questions; 03-Tables-and-fields.md (questions)
# paths: apps/api/app/routers/questions.py, apps/api/app/services/questions.py, apps/api/tests/unit/questions/test_list.py, apps/api/tests/integration/test_questions_list.py
# done: How to try it: on the compose stack, call listQuestions from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Open questions come with code, area and citation". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/questions/test_list.py.
@task:P2-QST-03 @phase:2 @module:questions @feature:answer-open-questions @area:backend @size:S
@depends:P2-QST-02,P1-AUTH-05 @req:SRC-05
@api:listQuestions @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List open questions with their sources
  As a product owner
  I want to list a project's questions with the source and locator that raised each
  So that I can answer them next to the sources

  @positive
  Scenario: Open questions come with code, area and citation
    Given 7 open questions Q-01 to Q-07
    When I GET /v1/projects/{id}/questions?status=open
    Then 7 items return, each with "code", "text", "area" and a "citation" of source and locator

  @negative
  Scenario: A project of another workspace is a 404
    When a member of "Acme" lists the project's questions
    Then the status is 404

  @negative
  Scenario: An unknown status filter is a 422
    When I request ?status=closed
    Then the status is 422

  @affected
  Scenario: Answered and deferred questions leave the open list
    Given Q-04 is answered
    When I list with status=open
    Then 6 items return

  @integration
  Scenario: List through the real API
    When I list questions on the compose stack after indexing
    Then the page matches the "QuestionPage" schema
