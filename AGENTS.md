# AGENTS.md · Engineering Co-Pilot repository

Read this first. `CLAUDE.md` points here, so every coding agent reads the same rules.

## Where things are

- Contract: `api/openapi.yaml` (source of truth for every API), `api/postman/`
- Backend: `apps/api` (FastAPI, SQLAlchemy 2, Celery, Alembic) · LLM gateway: `packages/llm`
- Frontend: `apps/web` (React 18, TypeScript, TanStack Router and Query, Midnight)
- Database reference: `db/schema.sql` and `docs/engineering-artifacts/03-Tables-and-fields.md`
- Skills: `skills/` (backend, frontend, shared); your task bundle lists the ones that apply

## Skills

- Backend — [`celery-job`](skills/backend/celery-job/SKILL.md), [`fastapi-endpoint`](skills/backend/fastapi-endpoint/SKILL.md), [`llm-gateway-call`](skills/backend/llm-gateway-call/SKILL.md), [`pytest-cases`](skills/backend/pytest-cases/SKILL.md), [`rls-and-tenancy`](skills/backend/rls-and-tenancy/SKILL.md), [`sqlalchemy-model-and-migration`](skills/backend/sqlalchemy-model-and-migration/SKILL.md)
- Frontend — [`midnight-ui`](skills/frontend/midnight-ui/SKILL.md), [`playwright-e2e`](skills/frontend/playwright-e2e/SKILL.md), [`react-feature-module`](skills/frontend/react-feature-module/SKILL.md), [`sse-streaming-ui`](skills/frontend/sse-streaming-ui/SKILL.md), [`tanstack-query-hooks`](skills/frontend/tanstack-query-hooks/SKILL.md), [`vitest-rtl-cases`](skills/frontend/vitest-rtl-cases/SKILL.md)
- Shared — [`contract-first-api`](skills/shared/contract-first-api/SKILL.md), [`task-bundle-workflow`](skills/shared/task-bundle-workflow/SKILL.md)

## How to work a task

Follow `skills/shared/task-bundle-workflow/SKILL.md`: read the bundle, branch `task/<TASK-ID>-<slug>` from `develop`, write the unit cases first (positive, negative, affected flows), implement, pass the local gate, open one PR, report status with `copilot status`.

## Local gate before a PR

- Backend: `ruff check . && ruff format --check . && mypy app packages && pytest -m unit --cov`
- Frontend: `npm run lint && npm run typecheck && npm run check:api-drift && npm test`

## Never

- Change files outside the paths your task names, except shared types the task needs.
- Edit `api/openapi.yaml`, migrations or tests just to make a failing check pass.
- Call an LLM provider SDK directly; use `packages/llm`.
- Read or write secrets, call real LLM providers in tests, disable a lint rule, or weaken an RLS policy.
- Accept a workspace ID from a request for authorisation.
- Merge, tag or deploy.

## When a rule is missing

Do not invent product behaviour to fill a missing rule. Stop and report: `copilot status <TASK-ID> blocked --note "<the question>"`. The Co-Pilot turns it into a change request. Do not invent product behaviour.

For tasks tracked by the build plan, use `python3 .claude/skills/copilot-phased-build-plan/scripts/task_status.py block <TASK-ID> --reason "<the question>"` when the Co-Pilot CLI is unavailable.
