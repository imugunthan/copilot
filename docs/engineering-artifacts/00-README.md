# Engineering Co-Pilot · Engineering artifacts

Dec 18, 2026 · Mugunthan C · Reckonsys · built from the Engineering Spec Pack (PRD, TDD, ADR log, AI pipelines, UX references)

This pack holds the 17 engineering artifacts for building the Engineering Co-Pilot: one Markdown document per artifact, plus the real files behind them under `repo/`, laid out where they go in the repository. Backend and frontend are covered separately wherever they differ: environment files, codebase structure, best practices, skills, Dockerfiles, CI workflows and dependencies.

## The 17 artifacts

| # | Artifact | Side | Document | Files in `repo/` |
| --- | --- | --- | --- | --- |
| 1 | OpenAPI spec (API contracts) | Contract | [01-OpenAPI-spec.md](01-OpenAPI-spec.md) | `api/openapi.yaml` (87 operations) |
| 2 | ERD diagram | Backend | [02-ERD.md](02-ERD.md) | n/a (Mermaid in the doc) |
| 3 | Tables and fields | Backend | [03-Tables-and-fields.md](03-Tables-and-fields.md) | `db/schema.sql` (32 tables) |
| 4 | Sample env | Both | [04-Sample-env.md](04-Sample-env.md) | `apps/api/.env.example`, `apps/web/.env.example` |
| 5 | Codebase structure | Both | [05-Codebase-structure.md](05-Codebase-structure.md) | `AGENTS.md` |
| 6 | Branching strategy | Both | [06-Branching-strategy.md](06-Branching-strategy.md) | n/a |
| 7 | Best practice guide | Backend, frontend | [07a backend](07a-Best-practices-backend.md) · [07b frontend](07b-Best-practices-frontend.md) | `apps/api/pyproject.toml` (lint and type rules) |
| 8 | Skills for coding agents | Both | [08-Skills-for-coding-agents.md](08-Skills-for-coding-agents.md) | `skills/` (14 SKILL.md files) |
| 9 | Third-party integrations | Both | [09-Third-party-integrations.md](09-Third-party-integrations.md) | n/a |
| 10 | CI pipeline | Both | [10-CI-pipeline.md](10-CI-pipeline.md) | `.github/workflows/backend.yml`, `frontend.yml`, `deploy.yml`, `.spectral.yaml`, `apps/web/scripts/check-bundle-size.mjs` |
| 11 | Docker setup for development | Both | [11-Docker-setup.md](11-Docker-setup.md) | `docker-compose.yml`, `apps/api/Dockerfile`, `apps/web/Dockerfile`, `apps/web/nginx.conf`, `infra/local/prototype-sandbox.conf` |
| 12 | Package dependency check | Both | [12-Package-dependency-check.md](12-Package-dependency-check.md) | `apps/api/pyproject.toml`, `requirements.lock`, `apps/web/package.json`, `package-lock.json` |
| 13 | Frontend router design | Frontend | [13-Router-design.md](13-Router-design.md) | n/a |
| 14 | State management | Frontend | [14-State-management.md](14-State-management.md) | n/a |
| 15 | Authentication | Both | [15-Authentication.md](15-Authentication.md) | n/a |
| 16 | Test strategy | Both | [16-Test-strategy.md](16-Test-strategy.md) | n/a |
| 17 | Postman collection | Contract | [17-Postman-collection.md](17-Postman-collection.md) | `api/postman/` (collection + 3 environments) |

## Checks run on these files

| Check | Result |
| --- | --- |
| `openapi.yaml` against the OpenAPI 3.1 schema (`openapi-spec-validator`) | Valid |
| Spectral `spectral:oas` lint | No errors, no warnings |
| TypeScript client generated with `openapi-typescript` 7.13, then `tsc --strict` | Compiles (4,800 lines of types) |
| `schema.sql` applied to PostgreSQL 16 | 32 tables, 31 RLS policies created |
| Row-level security | Another workspace sees 0 rows; the owning workspace sees its own |
| Backend dependencies resolved with uv for Python 3.12 | 151 pinned packages |
| Frontend dependencies resolved with npm, no peer conflicts | 455 packages |
| `pip-audit` and `npm audit` | No known vulnerabilities (Dec 18, 2026) |
| GitHub workflows with `actionlint` | Clean |
| `docker-compose.yml` against the Compose spec and `docker compose config` | Valid, 12 services (plus Playwright in the `e2e` profile) |
| Dockerfiles with hadolint | Clean |
| Postman collection parsed by `postman-collection`; every test script by Node | 87 requests; all scripts valid |
| Mermaid diagrams in every document, rendered with mermaid-cli | All render |

The images were not built and the stack was not run end to end here: Docker Hub isn't reachable from this workspace, and the application code doesn't exist yet.

## Decisions and flags for the tech lead

- **PyMuPDF licence.** PyMuPDF is AGPL-3.0 or commercial. Buy the Artifex licence, or switch PDF parsing to `pypdf` or `pdfminer.six`, before release.
- **React 18, TypeScript 5.9.** Kept for the Midnight bundle and `openapi-typescript`; upgrading is a later task.
- **Midnight package.** The design system needs publishing as an internal npm package; the name `@reckonsys/midnight` is a placeholder.
- **Contract additions beyond the TDD.** `workspaces.slug` with `Membership.workspaceSlug` (for `/w/<slug>` URLs), `POST /auth/switch-workspace`, `/projects/{id}/uploads` (presigned uploads), and the `llm_settings` table (32 tables). These are now in the TDD and the data-hierarchy summary.
- **Files the first tasks must add.** The CI workflows call `app/tools/check_rls.py`, `export_openapi.py`, `diff_openapi.py`, `infra/scripts/*.sh` and a Postman generator.

## Diagrams

Every diagram is Mermaid inside its document (GitHub, GitLab and VS Code render it). PNG copies are in `diagrams/` for other viewers.

## Where this goes in the repository

Copy `repo/` to the repository root, and put the Markdown documents in `docs/engineering-artifacts/`.
