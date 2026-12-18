# docs: 02-PRD.md § Status models, AC-12; 06-AI-pipeline-engineering-agents.md § Task bundle
# paths: apps/api/app/services/task_graph.py, apps/api/tests/unit/tasks/test_graph.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/tasks/test_graph.py and read the first scenario: "AC-12: TASK-213 is Blocked until TASK-212 is Implemented". Its effect shows in the tasks that build on it.
@task:P4-TASK-04 @phase:4 @module:tasks @feature:create-tasks @area:backend @size:M
@depends:P4-TASK-03 @req:TK-05 @ac:AC-12
@skills:celery-job,pytest-cases,rls-and-tenancy
Feature: Compute the dependency graph and task status
  As a tech lead
  I want task statuses Blocked, Ready, With agent, Implemented and Done computed from the dependency graph
  So that an agent never starts a task before its dependency is implemented

  @positive
  Scenario: AC-12: TASK-213 is Blocked until TASK-212 is Implemented
    Given "TASK-213" depends on "TASK-212"
    When "TASK-212" is not "Implemented"
    Then "TASK-213" is "Blocked"
    When "TASK-212" becomes "Implemented"
    Then "TASK-213" becomes "Ready"

  @negative
  Scenario: A dependency cycle is refused with the path
    Given "TASK-211" depends on "TASK-212" and "TASK-212" depends on "TASK-211"
    When the graph is built
    Then generation fails naming "TASK-211 > TASK-212 > TASK-211"

  @affected
  Scenario: A task marked for rework returns to Blocked or Ready by its dependencies
    When a change request sets "TASK-221" to rework
    Then its status is recomputed from the graph
