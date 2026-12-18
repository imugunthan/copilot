---
name: task-bundle-workflow
description: Use when you pick up a task from the Co-Pilot: how to read the bundle, the order of work and how to report back.
---
# Working a task bundle

`copilot pull <pack> --task <TASK-ID>` writes `.copilot/tasks/<TASK-ID>/`. Read only that folder and the repository.

## Order of work

1. Read `task.json`: `buildsOn`, `dependsOn`, `affects`, `definitionOfDone`.
2. Read `contracts/` (OpenAPI part, table DDL) and `context.md`. Do not invent fields that are not in the contracts.
3. Create the branch `task/<TASK-ID>-<short-slug>` from `develop`.
4. Write every unit case from `tests/unit.md` as a failing test. Mark each with its flow: `@pytest.mark.flow_positive|flow_negative|flow_affected` or `describe('positive' | 'negative' | 'affected')`.
5. Implement until they pass. Keep changes inside the paths the task names.
6. Run the local gate: lint, types, unit tests, coverage on changed files ≥ 80%.
7. Open one PR. Title `feat(<module>): <task title> [<TASK-ID>]`. Body: what changed, tests added per flow, anything outside scope.
8. `copilot status <TASK-ID> implemented --commit <sha> --tests junit.xml`.

## Stop and report instead of guessing

- A rule is missing (for example, what happens when an approver rejects): raise it with `copilot status <TASK-ID> blocked --note "<question>"`. The Co-Pilot turns it into a change request.
- A needed change is outside the task's paths.
- Two red CI runs on the same task.
