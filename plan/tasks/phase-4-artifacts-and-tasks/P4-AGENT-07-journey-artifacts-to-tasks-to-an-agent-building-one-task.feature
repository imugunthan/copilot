# docs: 16-Test-strategy.md § End-to-end journeys (Artifacts to tasks); playwright-e2e SKILL
# paths: apps/web/e2e/artifacts-to-tasks.spec.ts, tools/copilot-cli/tests/e2e/
# done: How to try it: run the suite yourself: apps/web/e2e/artifacts-to-tasks.spec.ts (journeys: npx playwright test apps/web/e2e/artifacts-to-tasks.spec.ts against the compose stack). It must pass for the phase gate.
@task:P4-AGENT-07 @phase:4 @module:agent @feature:run-coding-agent @area:test @size:M
@depends:P4-AGENT-06,P4-TASK-10,P4-ART-11,P4-TASK-09 @req:TK-06 @ac:AC-12 @nfr:NFR-08
@skills:playwright-e2e,task-bundle-workflow
Feature: Journey: artifacts to tasks to an agent building one task
  As a tech lead
  I want the full path from a published Spec Pack to an agent reporting a task
  So that gate G4 proves artifacts, tasks and the agent loop work together

  @positive @e2e
  Scenario: Generate artifacts, create tasks, send, pull and report
    Given the seeded project with "Spec Pack r3" published
    When I generate the 17 artifacts, create tasks, send the Ready ones, and the CLI pulls "TASK-211" and reports it implemented
    Then "TASK-211" shows "Implemented" and "TASK-212" becomes Ready

  @negative
  Scenario: Create tasks is disabled with 14 of 17 ready
    Given 14 of 17 artifacts are ready
    When I open Engineering artifacts
    Then Create tasks is disabled

  @affected
  Scenario: Blocked tasks are not sent
    When I choose Send ready tasks
    Then "TASK-213" stays Blocked

  @a11y
  Scenario: Artifacts and Tasks pass axe
    When axe runs
    Then there are no serious violations
