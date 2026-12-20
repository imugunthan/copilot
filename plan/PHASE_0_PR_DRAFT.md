# Draft PR — Phase 0 Engineering Co-Pilot scaffold

## What and why

Set up the monorepo, FastAPI and Vite scaffolds, local Docker Compose stack, and initial Alembic baseline. Add backend and frontend CI for linting, type-checking, tests, security scans, OpenAPI and Postman drift, and the frontend bundle budget. Add a dry-run workflow for previewing deployment steps.

## Review follow-up

- Pin the patched Trivy Action by commit SHA and select Trivy v0.77.0.
- Track the gate utility so plan validation and gate checks work from a clean checkout.
- Add **Backend required checks** and **Frontend required checks**. Both summaries report on every PR, shared Compose changes select both workflows, and pushes to `develop` and `main` run both full workflows.
- Make the default Vitest and Prettier commands select unit tests and hand-written files, respectively.
- Install locked Playwright dependencies inside Compose and run the browser against the web service’s loopback address.

## Task ID and requirements

Completes the 12 Phase 0 setup tasks in the [build plan](BUILD_PLAN.md#g0-local-verification). Final local G0 verification passed at `c8991b9`. **G0 remains pending hosted CI on `develop`.**

## Tests added

- **Positive** — Compose reached readiness, Alembic upgraded and rolled back cleanly, and Spectral reported zero warnings or errors.
- **Negative** — Local checks rejected missing RLS policies, insufficient changed-line coverage, breaking OpenAPI changes, stale generated types and Postman output, secret-looking `VITE_*` names, and an oversized bundle.
- **Affected flows** — All 21 backend unit tests passed with 96% changed-line coverage. Vitest, Playwright with axe, and Newman passed locally. The frontend bundle measured 43.7 KiB gzip against a 350 KiB budget. Dependency and license checks and the backend runtime image scan passed.

The final replay at `c8991b9` confirmed the [review fixes](BUILD_PLAN.md#phase-0-review-follow-up). Compose was healthy, and upgrade, downgrade, and re-upgrade passed in a disposable PostgreSQL database. The workflow fixtures exercised relevant and irrelevant changes and failed relevant checks. Plain `npm test`, `npm run format`, and `make test-web` passed. Containerized Playwright and axe passed from a clean checkout without host packages. The tracked utility validated the plan and blocked Phase 1 with G0 open. All three workflows passed `actionlint`, and the runtime image built from a clean checkout passed Trivy with zero fixable high or critical findings and zero reported secrets. The deployment scripts passed dry-run checks for all three environments.

## Contract change

Adds the initial OpenAPI contract, generated frontend types, and Postman collection. The FastAPI scaffold exposes `/healthz` for operational checks. CI checks implemented operations against the contract and temporarily allows planned operations to be absent from the scaffold export.

## Migration

Adds `0001_baseline` with `vector`, `citext`, a PostgreSQL 16 `uuidv7()` fallback, and shared trigger functions. Upgrade, downgrade to base, and re-upgrade passed in a disposable Compose database. The baseline creates no application tables. The cluster-wide `copilot_app` role persists across database-local downgrades.

## Screenshots

The Vite scaffold renders a placeholder. Playwright verifies that it renders and has no serious or critical accessibility findings.

## Risks

The final local replay found no remaining blockers before hosted CI. Both required summaries still need to pass on the same hosted `develop` commit. Newman currently exercises the scaffold health endpoint. The authenticated Postman collection needs application routes and seeded sessions from later phases. The deployment workflow runs in dry-run mode.

## Hosted CI checklist for G0

- [ ] Configure branch protection to require **Backend required checks** and **Frontend required checks**.
- [ ] Identify the `develop` commit that includes the Phase 0 changes and the five review fixes. Record its SHA.
- [ ] Confirm that the hosted **backend** workflow passed on that SHA, including lint and types, unit tests and the 80% changed-line gate, the migration cycle and RLS check, contract checks, Compose integration smoke, and security checks.
- [ ] Confirm that the hosted **frontend** workflow passed on the same SHA, including lint, formatting, types, API drift, unit tests, the production build and 350 KiB gzip budget, Playwright and axe, and dependency checks.
- [ ] Verify that both required summary jobs passed on that SHA and that the underlying backend and frontend jobs ran. If oasdiff reports that `main` predates the initial contract, record that bootstrap notice alongside the local baseline comparison.
- [ ] Record both hosted run links and the commit SHA in the [build plan](BUILD_PLAN.md#g0-local-verification). Then mark G0 passed in the [task tracker](TASK_STATUS.md) before starting Phase 1.

The Git remote, PR creation, and deployment remain deferred.
