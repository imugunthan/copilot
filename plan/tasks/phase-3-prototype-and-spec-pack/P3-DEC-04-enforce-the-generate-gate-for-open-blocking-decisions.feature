# docs: 02-PRD.md § Spec Pack (item 3), AC-08; 01-OpenAPI-spec.md § Documents (generateDocument 409)
# paths: apps/api/app/services/generation_gate.py, apps/api/tests/unit/documents/test_gate.py, apps/api/tests/integration/test_generate_gate.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/documents/test_gate.py and read the first scenario: "AC-08: two open blocking decisions stop the TDD generate". Its effect shows in the tasks that build on it.
@task:P3-DEC-04 @phase:3 @module:decisions @feature:spec-pack-sessions @area:backend @size:S
@depends:P3-DEC-03,P3-SPEC-03 @req:SP-03 @ac:AC-08
@skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Enforce the generate gate for open blocking decisions
  As a tech lead
  I want Generate refused while a blocking decision is open or the session is not closed
  So that no document is written on top of an undecided question

  @positive
  Scenario: AC-08: two open blocking decisions stop the TDD generate
    Given the TDD session has 2 open blocking decisions "D-004" and "D-005"
    When I POST generate for the TDD
    Then the status is 409 and the problem lists "D-004" and "D-005"

  @positive
  Scenario: Closing the session and resolving decisions allows Generate
    Given both decisions are decided and the session is closed
    When I POST generate
    Then the status is 202

  @negative
  Scenario: An open session also stops Generate
    Given the session is open
    When I POST generate
    Then the status is 409 saying to close the session

  @affected
  Scenario: The Spec Pack screen can read the blocking list
    When I GET the readiness for the TDD
    Then the same decision codes are returned

  @integration
  Scenario: Gate on the compose stack
    When I try to generate with an open blocking decision
    Then the 409 carries "errors[]" with the two codes
