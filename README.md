# Engineering Co-Pilot

This monorepo contains the API contract and Postman collection in `api/`, the FastAPI and React scaffolds in `apps/`, the reference schema in `db/`, and the shared gateway location in `packages/llm/`. See the [build plan](plan/BUILD_PLAN.md) and [engineering handover](docs/engineering-artifacts/00-README.md).

## Check the scaffold

Run `python3 -m unittest discover -s infra/tests` to verify the handover layout, environment file exclusions, and ownership rules. The Phase 0 app, Compose, migration, and CI tasks are tracked in [task status](plan/TASK_STATUS.md).

## Branches and review

Start each task on `task/<TASK-ID>-<slug>` from `develop` and open one pull request per task. Use `develop` for integration and `main` for releases.

Apply GitHub branch protection to both `main` and `develop`. Require pull requests, required checks, linear history through squash merges, and at least one approving review. Require two reviews for changes to paths owned by the tech lead, including approval from a code owner. Block direct pushes. Confirm the team handles and write access in [.github/CODEOWNERS](.github/CODEOWNERS) before enabling code-owner review. Check names and release flows are listed in the [branching strategy](docs/engineering-artifacts/06-Branching-strategy.md).
