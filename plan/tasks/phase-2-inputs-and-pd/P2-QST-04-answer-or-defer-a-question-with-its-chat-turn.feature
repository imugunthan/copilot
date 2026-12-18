# docs: 02-PRD.md § Sources (item 4), § Acceptance criteria (AC-02); 01-OpenAPI-spec.md § Questions; 03-Tables-and-fields.md (questions)
# paths: apps/api/app/routers/questions.py, apps/api/app/services/questions.py, apps/api/tests/unit/questions/test_answer_defer.py, apps/api/tests/integration/test_answer_defer.py
# done: How to try it: on the compose stack, call answerQuestion,deferQuestion from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Answering links the chat turn". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/questions/test_answer_defer.py.
# note: The prototype says an answer is "saved as a decision straight away" (D-xxx). The schema links an answer to a chat turn. OP-13: decide whether an answer also creates a decision.
@task:P2-QST-04 @phase:2 @module:questions @feature:answer-open-questions @area:backend @size:M
@depends:P2-QST-03,P2-CHAT-02,P1-AUDIT-02 @req:SRC-06 @ac:AC-02
@api:answerQuestion,deferQuestion @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Answer or defer a question with its chat turn
  As a product owner
  I want to answer a question or defer it with a reason that stays in the register
  So that every answer is stored with the chat turn it came from and every deferral is an open unknown

  @positive
  Scenario: Answering links the chat turn
    When I POST /v1/questions/{id}/answer for "Q-01" with the answer "Delivery manager" and a turn id
    Then the status is 200, "status" is "answered" and "answerTurnId" is that turn

  @positive
  Scenario: Deferring keeps the question in the register with its reason
    When I POST /v1/questions/{id}/defer for "Q-05" with reason "Client to confirm"
    Then "status" is "deferred" and "deferReason" is "Client to confirm"

  @negative
  Scenario: A short or missing reason is a 422
    When I defer with reasons "" and "ab"
    Then each answers 422 naming "reason"

  @negative
  Scenario: An answered question cannot be answered again (409)
    Given "Q-01" is answered
    When I answer it again
    Then the status is 409

  @affected
  Scenario: AC-02: five answered and two deferred leave no open questions
    Given 7 open questions
    When I answer 5 and defer 2 with reasons
    Then the open list is empty and the Overview shows 2 open unknowns

  @integration
  Scenario: Answer and defer through the real API
    When I answer one and defer one on the compose stack
    Then GET /v1/projects/{id}/questions shows both new statuses
