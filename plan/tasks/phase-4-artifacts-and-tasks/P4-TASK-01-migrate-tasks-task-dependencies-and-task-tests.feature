# docs: 03-Tables-and-fields.md § Tasks (tasks, task_dependencies, task_tests); 08-Data-hierarchy.md § ID conventions (TASK-211); schema.sql (tasks_tenant)
# paths: apps/api/migrations/versions/0017_tasks.py, apps/api/app/models/task.py, apps/api/tests/unit/models/test_tasks.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check tasks,task_dependencies,task_tests with psql (\d) and run pytest apps/api/tests/unit/models/test_tasks.py.
@task:P4-TASK-01 @phase:4 @module:tasks @feature:create-tasks @area:data @size:M
@depends:P4-ART-01,P2-REQ-01 @nfr:NFR-06
@table:tasks,task_dependencies,task_tests @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate tasks, task_dependencies and task_tests
  As a tech lead
  I want the task, dependency and test tables with status, module, feature and trace links to requirements and artifacts
  So that tasks are built from artifacts and know their dependencies and tests

  @positive
  Scenario: A task stores code, module, feature, status and its tests
    When "TASK-211" "Escalation request endpoint" with module "Recruitment escalation" and feature "Escalate demand" is inserted with 3 tests
    Then the row exists with status "blocked" and the tests are linked as positive, negative and affected

  @negative
  Scenario: A task cannot depend on itself
    When "TASK-211" depends on "TASK-211"
    Then the CHECK constraint fails

  @negative
  Scenario: A duplicate dependency is rejected
    Given "TASK-213" depends on "TASK-212"
    When the same dependency is inserted again
    Then the primary key fails

  @affected
  Scenario: A test kind outside positive, negative, affected and integration is rejected
    When a task test of kind "smoke" is inserted
    Then the enum rejects it
