# Engineering Co-Pilot · Codebase structure

Artifact 05 of 17 · backend and frontend · Dec 18, 2026

One monorepo holds the contract, the backend, the frontend and the infrastructure, so an API change, its migration and its UI change land in one PR. Backend and frontend have their own toolchains, lockfiles, Dockerfiles and CI workflows, and either can be built and deployed on its own.

## Repository root

```text
copilot/
├── api/                     Contract: openapi.yaml, postman/ (collection + environments)
├── apps/
│   ├── api/                 Backend: FastAPI app, Celery workers, migrations (Python 3.12)
│   └── web/                 Frontend: React 18 + Vite web app (TypeScript)
├── packages/
│   └── llm/                 LLM gateway and provider adapters (Python; used by apps/api)
├── skills/                  SKILL.md files for coding agents (backend/, frontend/, shared/)
├── infra/
│   ├── terraform/           modules/ and envs/{dev,staging,production}
│   ├── scripts/             run-migrations.sh, deploy-services.sh
│   └── local/               prototype-sandbox.conf for docker compose
├── docs/                    Product Definition, Spec Pack and these artifacts (Markdown)
├── .github/                 workflows/ (backend, frontend, deploy), CODEOWNERS, PR template
├── docker-compose.yml       Local stack
├── AGENTS.md                Rules every coding agent reads first (CLAUDE.md points here)
├── .spectral.yaml           Contract lint rules
└── README.md
```

## Backend: `apps/api`

```text
apps/api/
├── app/
│   ├── main.py              FastAPI app: middleware (request ID, tenancy, CSRF, CORS), routers, error handlers
│   ├── settings.py          pydantic-settings; validates every env variable at start-up
│   ├── deps.py              CurrentUser, Db, require_project_role, require_workspace_admin, agent_token
│   ├── errors.py            AppError and the RFC 9457 problem handler
│   ├── db.py                async engine, session factory, SET LOCAL app.workspace_id per transaction
│   ├── routers/             one module per OpenAPI tag: auth, workspaces, projects, sources, questions,
│   │                        sessions, requirements, documents, spec_pack, prototype, artifacts, tasks,
│   │                        change_requests, trace, skills, llm, jobs, agent, audit
│   ├── schemas/             Pydantic request and response models (camelCase aliases)
│   ├── models/              SQLAlchemy 2 models; TenantBase adds id, workspace_id, created_at
│   ├── services/            business rules, one module per domain; the only layer that writes
│   ├── pipelines/           context building, retrieval, skill runs, output checks (product AI)
│   ├── ingest/              parsers: pdf.py, docx.py, transcript.py, image.py (vision), repo.py (tree-sitter)
│   ├── artifacts/           one generator and checker per artifact kind (17)
│   ├── worker/
│   │   ├── celery_app.py    queues: ingest, generate, artifacts, impact, export; beat schedule
│   │   ├── context.py       job_context(): tenancy, progress, retries
│   │   └── tasks/           index_source, extract_questions, generate_document, generate_artifacts,
│   │                        generate_tasks, impact_analysis, apply_change, export
│   ├── security/            jwt.py, oidc.py, magic_link.py, crypto.py (envelope encryption), csrf.py
│   ├── integrations/        s3.py, ses.py, git_github.py, git_gitlab.py, git_bitbucket.py, clamav.py
│   ├── observability/       structlog setup, OpenTelemetry, Sentry
│   └── tools/               check_rls.py, export_openapi.py, diff_openapi.py, seed.py
├── migrations/              Alembic env and versions/; templates/rls.py
├── tests/
│   ├── unit/                per domain, mirrors app/
│   ├── integration/         docker compose; test_cross_tenant.py covers every operation
│   ├── contract/            schemathesis config
│   ├── fixtures/llm/        recorded LLM responses for the fake provider
│   └── factories.py
├── pyproject.toml           dependencies, ruff, mypy, pytest, coverage
├── requirements.lock        uv-compiled lock of every runtime and dev package
├── alembic.ini
├── Dockerfile               targets: dev, runtime (API and workers share the image)
└── .env.example
```

**Layering rule:** routers → services → models. Routers never touch models directly; services never import routers; `pipelines/` and `artifacts/` call LLMs only through `packages/llm`.

## LLM gateway: `packages/llm`

```text
packages/llm/
├── gateway.py               complete(), stream(), embed(); routing, fallback, retries, metering
├── adapters/                anthropic.py, openai.py, azure_openai.py, google.py
├── fake.py                  replays tests/fixtures/llm by request hash (LLM_FAKE_PROVIDER)
├── messages.py              Message.system/user/source; source text marked as data
├── budget.py                monthly cap per workspace, token ceilings per call
└── scrub.py                 removes secrets and, if enabled, personal names from prompts
```

## Frontend: `apps/web`

```text
apps/web/
├── src/
│   ├── main.tsx             providers: QueryClient, Router, theme, error boundary
│   ├── routes/              TanStack Router file routes (see 13-Router-design.md)
│   │   ├── __root.tsx       shell: SideNav, TopBar, toasts
│   │   ├── sign-in.tsx
│   │   └── w.$workspaceSlug/
│   │       ├── projects.tsx
│   │       ├── p.$projectId/{index,sources,pd,prototype,spec-pack,artifacts,tasks,change-requests,trace}.tsx
│   │       └── admin/{llm-providers,skills}.tsx
│   ├── features/            one folder per feature: api.ts, components, logic, tests, index.ts
│   │                        projects, overview, sources, questions, chat, pd, requirements, prototype,
│   │                        spec-pack, viewer, artifacts, tasks, change-requests, trace, skills, llm-admin
│   ├── components/          product components from the UX references: ChatDrawer, DocCard,
│   │                        DocumentViewer, VersionCompare, PrototypeFrame, OpenApiView, ErdView,
│   │                        PipelineView, TaskCard, ImpactList …
│   ├── api/                 schema.d.ts (generated), client.ts (openapi-fetch + CSRF + refresh), keys.ts
│   ├── stores/              Zustand UI stores only (see 14-State-management.md)
│   ├── lib/                 sse.ts, markdown.ts (markdown-it + DOMPurify), diff-view.ts, format.ts
│   ├── styles/              tokens.css (generated from Midnight tokens.json), app.css
│   └── test/                setup.ts, handlers.ts (MSW from OpenAPI examples), renderWithProviders.tsx
├── e2e/                     Playwright journeys and fixtures (prototype.html)
├── scripts/                 check-bundle-size.mjs
├── package.json, package-lock.json
├── vite.config.ts, vitest.config.ts, playwright.config.ts, eslint.config.js, tsconfig.json
├── Dockerfile               targets: dev, build, runtime (nginx)
├── nginx.conf
└── .env.example
```

**Layering rule:** routes → features → components → api/lib. Features import each other only through their `index.ts`; `components/` never imports from `features/`.

## Ownership (CODEOWNERS)

| Path | Owners |
| --- | --- |
| `api/openapi.yaml` | Tech lead + one backend and one frontend engineer |
| `apps/api/app/security/`, `migrations/`, `packages/llm/` | Tech lead |
| `apps/api/**` | Backend team |
| `apps/web/**` | Frontend team |
| `infra/**`, `.github/workflows/**` | Tech lead (DevOps) |
| `skills/**`, `AGENTS.md` | Tech lead |
