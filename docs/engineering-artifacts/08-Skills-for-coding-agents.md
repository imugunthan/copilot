# Engineering Co-Pilot · Skills for coding agents

Artifact 08 of 17 · backend, frontend and shared · Dec 18, 2026

14 skills tell coding agents how this codebase is built: 6 for the backend, 6 for the frontend and 2 shared. Each is a `SKILL.md` under [`repo/skills/`](repo/skills/), with a name, a one-line description of when to use it, rules, a worked example and a done checklist. A task bundle names the skills that apply (`task.json → skills`), and the agent reads only those.

## Skill list

| Area | Skill | Use it when | File |
| --- | --- | --- | --- |
| Shared | `task-bundle-workflow` | Picking up any task: order of work, branch, PR, reporting back, when to stop | [SKILL.md](repo/skills/shared/task-bundle-workflow/SKILL.md) |
| Shared | `contract-first-api` | Any API change: YAML first, lint, breaking check, router, client regeneration | [SKILL.md](repo/skills/shared/contract-first-api/SKILL.md) |
| Backend | `fastapi-endpoint` | Adding or changing a route | [SKILL.md](repo/skills/backend/fastapi-endpoint/SKILL.md) |
| Backend | `sqlalchemy-model-and-migration` | Adding a table or column, with its Alembic migration and RLS policy | [SKILL.md](repo/skills/backend/sqlalchemy-model-and-migration/SKILL.md) |
| Backend | `celery-job` | Work over 2 seconds: indexing, generation, export, impact | [SKILL.md](repo/skills/backend/celery-job/SKILL.md) |
| Backend | `llm-gateway-call` | Any LLM call: through `packages/llm`, structured output, fake provider in tests | [SKILL.md](repo/skills/backend/llm-gateway-call/SKILL.md) |
| Backend | `pytest-cases` | Writing backend tests from a bundle: positive, negative, affected flows | [SKILL.md](repo/skills/backend/pytest-cases/SKILL.md) |
| Backend | `rls-and-tenancy` | Data access, sessions, workers, storage keys, the cross-tenant test | [SKILL.md](repo/skills/backend/rls-and-tenancy/SKILL.md) |
| Frontend | `react-feature-module` | A new screen or feature folder | [SKILL.md](repo/skills/frontend/react-feature-module/SKILL.md) |
| Frontend | `tanstack-query-hooks` | Reading or writing API data, query keys, invalidation of affected queries | [SKILL.md](repo/skills/frontend/tanstack-query-hooks/SKILL.md) |
| Frontend | `midnight-ui` | Any UI: Midnight components and tokens, the custom components list | [SKILL.md](repo/skills/frontend/midnight-ui/SKILL.md) |
| Frontend | `sse-streaming-ui` | Chat drawers and job progress over server-sent events | [SKILL.md](repo/skills/frontend/sse-streaming-ui/SKILL.md) |
| Frontend | `vitest-rtl-cases` | Unit and component tests from a bundle | [SKILL.md](repo/skills/frontend/vitest-rtl-cases/SKILL.md) |
| Frontend | `playwright-e2e` | End-to-end journeys and axe accessibility checks | [SKILL.md](repo/skills/frontend/playwright-e2e/SKILL.md) |

## Which skills a task gets

| Task area | Skills in the bundle |
| --- | --- |
| Backend API | task-bundle-workflow, contract-first-api, fastapi-endpoint, pytest-cases, rls-and-tenancy |
| Data / migration | task-bundle-workflow, sqlalchemy-model-and-migration, rls-and-tenancy, pytest-cases |
| Background job or AI pipeline | task-bundle-workflow, celery-job, llm-gateway-call, pytest-cases |
| Frontend screen | task-bundle-workflow, react-feature-module, tanstack-query-hooks, midnight-ui, vitest-rtl-cases |
| Chat or progress UI | the frontend screen set plus sse-streaming-ui |
| Journey or release test | task-bundle-workflow, playwright-e2e |

## How skills are maintained

- Skills live in the repository and change through PRs owned by the tech lead (CODEOWNERS), so agent instructions are reviewed like code.
- `AGENTS.md` at the root lists the skills and the rules every agent follows; `CLAUDE.md` points to it.
- When a review finds the same mistake twice, the fix goes into the matching skill, not only into the PR.
- The Co-Pilot's own Skills screen holds the product's document-generation skills (pd-discovery, prd-writer, tdd-architect …). Those are a different set: they generate documents, while these guide agents writing code.
