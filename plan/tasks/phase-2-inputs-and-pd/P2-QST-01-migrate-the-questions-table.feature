# docs: 03-Tables-and-fields.md § Sources and questions (questions); 08-Data-hierarchy.md § Alignment with the prototype (Open unknowns)
# paths: apps/api/migrations/versions/0010_questions.py, apps/api/app/models/question.py, apps/api/tests/unit/models/test_questions.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check questions with psql (\d) and run pytest apps/api/tests/unit/models/test_questions.py.
@task:P2-QST-01 @phase:2 @module:questions @feature:answer-open-questions @area:data @size:S
@depends:P2-SRC-01,P2-CHAT-01 @nfr:NFR-01
@table:questions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate the questions table
  As a tech lead
  I want the questions table with a required defer reason and a unique code per project
  So that open unknowns are stored with the passage that raised them

  @positive
  Scenario: A question stores code, text, area and its chunk
    When "Q-04" "Which recruitment system receives the escalation request?" with area "Integration" and the chunk "Staffing_policy.docx §4" is inserted
    Then the row exists with status "open"

  @negative
  Scenario: Deferring without a reason is rejected
    When a question is updated to "deferred" with no "defer_reason"
    Then the CHECK constraint fails

  @negative
  Scenario: A duplicate code in one project is rejected
    Given "Q-04" exists in "Trackonomy staffing"
    When another "Q-04" is inserted in that project
    Then the unique (project_id, code) constraint fails

  @affected
  Scenario: A deferred question can name the slice it blocks
    When "blocks_slice" is set to "Recruitment escalation"
    Then the row stores it for the Spec Pack readiness view
