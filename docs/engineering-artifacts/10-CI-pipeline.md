# Engineering Co-Pilot · CI pipeline

Artifact 10 of 17 · backend and frontend · Dec 18, 2026

CI runs on GitHub Actions in three workflows: [`backend.yml`](repo/.github/workflows/backend.yml), [`frontend.yml`](repo/.github/workflows/frontend.yml) and [`deploy.yml`](repo/.github/workflows/deploy.yml). Backend and frontend run separately and only when their paths change; a change to `api/openapi.yaml` runs both. All three workflows pass `actionlint`.

## Backend workflow

```mermaid
flowchart LR
  L["Lint and types<br/>ruff · ruff format · mypy --strict"] --> U["Unit tests<br/>pytest -m unit · diff-cover ≥ 80%"]
  L --> M["Migrations<br/>upgrade → downgrade → upgrade · RLS check"]
  L --> C["Contract<br/>code = openapi.yaml · oasdiff breaking · Spectral"]
  L --> S["Security<br/>pip-audit · licences · Trivy image scan"]
  U --> I["Integration<br/>docker compose · cross-tenant · Newman · Schemathesis"]
  M --> I
```

| Job | Runs | Fails when |
| --- | --- | --- |
| Lint and types | `ruff check`, `ruff format --check`, `mypy app packages` | Any finding |
| Unit tests | `pytest -m unit --cov`, `diff-cover --fail-under=80` | A test fails or changed lines are under 80% covered |
| Migrations | Alembic up, down, up on pgvector Postgres 16; `app.tools.check_rls` | A migration fails or a tenant table has no RLS policy |
| Contract | Export FastAPI's schema and diff with `api/openapi.yaml`; `oasdiff breaking` against `main`; Spectral | Code and contract differ, a breaking change, or a lint warning |
| Integration | docker compose with the fake LLM; `pytest -m integration`; Newman runs the Postman collection; Schemathesis property tests | Any failure; the cross-tenant test returns anything but 404 |
| Security | `pip-audit --strict`, licence allow-list, Docker build, Trivy (critical and high, fixable) | A known vulnerability or a GPL/AGPL licence |

## Frontend workflow

```mermaid
flowchart LR
  K["Checks<br/>ESLint · Prettier · tsc · API drift"] --> T["Unit and component<br/>Vitest + Testing Library · coverage"]
  K --> B["Build<br/>vite build · bundle budget 350 KB"]
  K --> A["Security<br/>npm audit · licences"]
  T --> E["E2E and accessibility<br/>Playwright + axe on the compose stack"]
  B --> E
```

| Job | Runs | Fails when |
| --- | --- | --- |
| Checks | `npm run lint`, `format`, `typecheck`, `check:api-drift` | Any warning, a type error, or `schema.d.ts` out of date |
| Unit and component | `vitest run --coverage` | A test fails or changed lines are under 80% covered |
| Build | `vite build` with production variables; `scripts/check-bundle-size.mjs` | Build error or initial JS over 350 KB gzip |
| E2E and accessibility | Playwright journeys with axe against docker compose | A journey fails or a serious accessibility finding |
| Security | `npm audit --audit-level=high --omit=dev`; licence allow-list | A high or critical advisory in production dependencies |

## Deploy workflow

| Trigger | Environment | Steps |
| --- | --- | --- |
| Merge to `develop` | dev | Build backend image → ECR → migrations as a one-off ECS task → roll API, workers, beat → build web → S3 sync → CloudFront invalidation |
| Tag `rc-*` | staging | Same, plus smoke tests and the Postman collection against staging |
| Tag `v*` | production | Same, with manual approval in the GitHub environment |

AWS access uses GitHub OIDC (`id-token: write`) to assume a deploy role; there are no long-lived AWS keys in GitHub. Environment variables for the web build come from GitHub environment variables; backend secrets stay in AWS.

## Required checks for merging

Require the `Backend required checks` and `Frontend required checks` summary jobs in branch protection. Both report on every pull request. They require the checks below when the pull request changes relevant files. Changes to Compose or `infra/local/` are relevant to both workflows. Pushes to `develop` and `main` run both full workflows.

| Branch | Backend | Frontend |
| --- | --- | --- |
| `develop` | lint, unit, migrations, contract, security; integration when `apps/api` or `api/` changed | checks, unit, build, security; e2e when routes or `api/` changed |
| `main` | all of the above, plus staging smoke tests on the release tag | all of the above |

## Files the team creates with the first tasks

The workflows call these, so they belong in phase 1: `app/tools/check_rls.py`, `app/tools/export_openapi.py`, `app/tools/diff_openapi.py`, `infra/scripts/run-migrations.sh`, `infra/scripts/deploy-services.sh`, and the Playwright config. `apps/web/scripts/check-bundle-size.mjs` and `.spectral.yaml` are already in this pack.

## Targets

- Backend PR pipeline under 12 minutes, frontend under 10 minutes (caches for uv and npm; jobs in parallel).
- Flaky tests are quarantined within a day (`@pytest.mark.flaky` or `test.fixme`) with an issue, never retried silently.
