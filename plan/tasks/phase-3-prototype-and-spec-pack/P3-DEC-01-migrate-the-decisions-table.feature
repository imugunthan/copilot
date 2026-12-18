# docs: 03-Tables-and-fields.md § Sessions and decisions (decisions); 08-Data-hierarchy.md § ID conventions (D-004)
# paths: apps/api/migrations/versions/0014_decisions.py, apps/api/app/models/decision.py, apps/api/tests/unit/models/test_decisions.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check decisions with psql (\d) and run pytest apps/api/tests/unit/models/test_decisions.py.
@task:P3-DEC-01 @phase:3 @module:decisions @feature:spec-pack-sessions @area:data @size:S
@depends:P2-CHAT-01
@table:decisions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate the decisions table
  As a tech lead
  I want a decisions table with options, chosen option, reason, owner and a blocking flag
  So that the decision log and the ADR come from one place

  @positive
  Scenario: A decision stores its options and the chosen one
    When "D-004" "Which queue runs the jobs?" with options "Celery and Redis" and "SQS" is inserted
    Then the row is stored as "proposed"

  @negative
  Scenario: A decided row without a reason or owner is rejected
    When "D-004" is set to "decided" with no "reason"
    Then the CHECK constraint fails

  @negative
  Scenario: A duplicate code in one project is rejected
    Given "D-004" exists
    When another "D-004" is inserted in the project
    Then the unique constraint fails

  @affected
  Scenario: A blocking decision keeps its target document
    When "D-005" is blocking "tdd"
    Then the row stores "blocks_document" "tdd"
