# Engineering Co-Pilot · Package dependencies and dependency check

Artifact 12 of 17 · backend and frontend · Dec 18, 2026

Both dependency trees resolve and are clean today. The backend has 30 direct runtime and 11 dev dependencies, and resolves to 151 pinned packages for Python 3.12 (uv). The frontend has 12 runtime and 21 dev dependencies, and resolves to 455 packages (npm). On Dec 18, 2026, `pip-audit` and `npm audit` reported **no known vulnerabilities** in either tree. Manifests and lockfiles: [`pyproject.toml`](repo/apps/api/pyproject.toml), [`requirements.lock`](repo/apps/api/requirements.lock), [`package.json`](repo/apps/web/package.json), [`package-lock.json`](repo/apps/web/package-lock.json).

## Backend (Python 3.12)

| Purpose | Packages (pinned) |
| --- | --- |
| Web framework | fastapi 0.168.3 · uvicorn[standard] 0.58.0 · pydantic 2.14.4 · pydantic-settings 2.16.4 · python-multipart 0.0.36 · sse-starlette 4.0.1 |
| Database | sqlalchemy[asyncio] 2.1.10 · asyncpg 0.32.0 · alembic 1.20.1 · pgvector 0.5.1 |
| Jobs and cache | celery[redis] 5.7.0 · redis 8.2.1 |
| Auth and crypto | pyjwt[crypto] 2.15.1 · authlib 1.9.12 · cryptography 51.0.1 |
| LLM providers (gateway only) | anthropic 2.22.0 · openai 3.73.0 · google-genai 3.11.1 |
| AWS | boto3 1.45.3 |
| Parsing and export | pymupdf 2.2 · python-docx 1.2.0 · webvtt-py 0.9.0 · tree-sitter 0.27.0 · tree-sitter-language-pack 2.2.0 · pypandoc 1.17 · clamd 1.0.2 |
| HTTP and observability | httpx 0.29.0 · structlog 26.1.0 · opentelemetry-sdk 1.46.2 · opentelemetry-instrumentation-fastapi 0.67b2 |
| Dev and test | pytest 9.2.0 · pytest-asyncio 1.5.0 · pytest-cov 7.1.0 · diff-cover 12.0.0 · factory-boy 3.3.3 · respx 0.23.1 · testcontainers[postgres,redis] 4.15.0 · schemathesis 4.36.3 · ruff 0.17.8 · mypy 2.5.0 · pip-audit 2.10.1 |

System packages in the image: pandoc, git, libmagic.

## Frontend (Node 22, npm)

| Purpose | Packages (pinned) |
| --- | --- |
| UI runtime | react 18.3.1 · react-dom 18.3.1 |
| Routing and data | @tanstack/react-router 1.171.0 · @tanstack/react-query 5.108.8 · openapi-fetch 0.17.0 · zustand 5.1.0 |
| Forms and validation | react-hook-form 7.93.0 · zod 4.6.7 |
| Documents | markdown-it 15.1.0 · dompurify 3.5.1 · mermaid 13.0.0 · shiki 4.6.1 |
| Build | vite 8.4.4 · @vitejs/plugin-react 6.3.1 · @tanstack/router-plugin 1.170.1 · typescript 5.9.3 · openapi-typescript 7.13.0 |
| Test | vitest 5.1.2 · @vitest/coverage-v8 5.1.2 · jsdom 31.3.0 · @testing-library/react 16.3.3 · @testing-library/user-event 14.6.15 · @testing-library/jest-dom 8.0.0 · msw 3.0.11 · @playwright/test 1.66.1 · @axe-core/playwright 4.14.1 |
| Quality | eslint 10.17.0 · typescript-eslint 8.76.0 · eslint-plugin-react-hooks 7.1.1 · prettier 3.10.3 |
| Types | @types/react 18.3.33 · @types/react-dom 18.3.7 · @types/markdown-it 14.2.0 |

The Midnight design-system components are not in this list yet: they come from the Reckonsys Midnight bundle, which needs publishing as an internal package (name to confirm; the skills use `@reckonsys/midnight`).

## Version decisions found while resolving

| Decision | Reason |
| --- | --- |
| React 18.3.1, not 19.3 | Matches the TDD and the Midnight bundle, which is built for React 18. Upgrade to 19 is a separate task once Midnight supports it. |
| TypeScript 5.9.3, not 7.x or 6.x | `openapi-typescript` 7.13 needs TypeScript 5, and `typescript-eslint` supports below 6.1. |
| npm, not pnpm | One lockfile verified here (`package-lock.json`); CI uses `npm ci`. |
| `opentelemetry-instrumentation-fastapi` 0.67b2 | The instrumentation packages are published only as pre-releases; pinned exactly. |

## The dependency check (CI and weekly)

| Check | Backend | Frontend | Fails on |
| --- | --- | --- | --- |
| Known vulnerabilities | `pip-audit -r requirements.lock --strict` | `npm audit --audit-level=high --omit=dev` | High or critical (frontend), any known (backend) |
| Licences | `pip-licenses` allow-list | `license-checker-rseidelsohn` allow-list | GPL-3.0, AGPL-3.0 in shipped code |
| Container image | Trivy on the runtime image | n/a (static files) | Critical or high with a fix available |
| Lock freshness | `uv pip compile` in CI must produce the committed lock | `npm ci` refuses a stale lock | Lock out of date |
| Peer conflicts | n/a | `npm ci` without `--legacy-peer-deps` | Any peer conflict |
| Updates | Renovate weekly, grouped: patch auto-merge when green; minor and major as PRs | Same | n/a |

Allowed licences: MIT, BSD-2/3-Clause, Apache-2.0, ISC, MPL-2.0, PSF, 0BSD, Python-2.0, BlueOak-1.0.0, CC0-1.0. PyMuPDF is AGPL-3.0 or commercial: **the team must buy the Artifex commercial licence or switch PDF parsing to `pypdf`/`pdfminer.six` before release**. The licence check will flag it until then.

## Adding a dependency

1. Check licence, maintenance (a release in the last 12 months) and size (frontend: Bundlephobia size against the 350 KB budget).
2. Add it pinned in `pyproject.toml` or `package.json`, regenerate the lock, and list it in the PR with its reason.
3. Update this page in the same PR.
