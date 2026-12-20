# Engineering Co-Pilot · Task status

Generated from `plan/task-status.json` at 2026-12-20T12:32:18+00:00. Do not edit by hand; run `task_status.py report`.

**12 of 183 tasks done (6%).** 171 todo, 0 in progress, 0 blocked, 12 done.

## Phases

| Phase | Name | Done | In progress | Blocked | To do | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | Setup | 12 / 12 | 0 | 0 | 0 | open |
| 1 | Foundation | 0 / 38 | 0 | 0 | 38 | open |
| 2 | Inputs and Product Definition | 0 / 44 | 0 | 0 | 44 | open |
| 3 | Prototype and Spec Pack | 0 / 27 | 0 | 0 | 27 | open |
| 4 | Engineering artifacts and tasks | 0 / 28 | 0 | 0 | 28 | open |
| 5 | Change and traceability | 0 / 20 | 0 | 0 | 20 | open |
| 6 | Hardening and release | 0 / 14 | 0 | 0 | 14 | open |

## Phase 0 · Setup

### ci (5 / 5)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P0-CI-01 | Make the backend workflow green on the empty app | infra | done | P0-REPO-03, P0-DEV-03 | 2026-12-20 10:20 |
| P0-CI-02 | Add the contract tooling: export, diff, Spectral and oasdiff | infra | done | P0-CI-01 | 2026-12-20 12:17 |
| P0-CI-03 | Make the frontend workflow green with the bundle budget | infra | done | P0-REPO-04, P0-CI-02 | 2026-12-20 12:24 |
| P0-CI-04 | Add the Postman generator and the integration job wiring | infra | done | P0-CI-02, P0-DEV-01 | 2026-12-20 12:30 |
| P0-CI-05 | Add the deploy scripts and lint the deploy workflow | infra | done | P0-CI-01, P0-CI-03 | 2026-12-20 12:32 |

### dev-env (3 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P0-DEV-01 | Bring the docker compose stack up healthy | infra | done | P0-REPO-03, P0-REPO-04 | 2026-12-20 08:59 |
| P0-DEV-02 | Add the Makefile and the seed command stub | infra | done | P0-DEV-01 | 2026-12-20 09:37 |
| P0-DEV-03 | Create the empty Alembic baseline with the three extensions | data | done | P0-REPO-03 | 2026-12-20 09:43 |

### repo (4 / 4)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P0-REPO-01 | Scaffold the monorepo from the handover pack | infra | done |  | 2026-12-18 10:03 |
| P0-REPO-02 | Add AGENTS.md, CLAUDE.md pointer and the PR template | infra | done | P0-REPO-01 | 2026-12-18 10:03 |
| P0-REPO-03 | Create the empty FastAPI app with a health check and sanity test | backend | done | P0-REPO-01 | 2026-12-18 10:24 |
| P0-REPO-04 | Create the empty Vite web app toolchain | infra | done | P0-REPO-01 | 2026-12-18 10:15 |

## Phase 1 · Foundation

### audit (0 / 2)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-AUDIT-01 | Migrate the append-only audit_events table | data | todo | P1-WS-01 |  |
| P1-AUDIT-02 | Write audit events from a single service | backend | todo | P1-AUDIT-01, P1-PLAT-02 |  |

### auth (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-AUTH-01 | Issue JWT cookies, CSRF and rotating refresh tokens | backend | todo | P1-PLAT-02, P1-PLAT-05, P1-WS-01 |  |
| P1-AUTH-02 | Sign in with an emailed magic link | backend | todo | P1-AUTH-01, P1-PLAT-05 |  |
| P1-AUTH-03 | Sign in with Google or Microsoft through OIDC and PKCE | backend | todo | P1-AUTH-01 |  |
| P1-AUTH-04 | Return the current user and switch workspace | backend | todo | P1-AUTH-01, P1-WS-01 |  |
| P1-AUTH-05 | Add role dependencies and the every-route-has-a-rule test | backend | todo | P1-AUTH-01, P1-PROJ-01 |  |
| P1-AUTH-06 | Journey: sign in by magic link end to end | test | todo | P1-SHELL-04, P1-AUTH-02, P1-AUTH-04 |  |

### jobs (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-JOB-01 | Migrate the jobs table | data | todo | P1-PROJ-01 |  |
| P1-JOB-02 | Create the Celery app, queues and job_context | ai | todo | P1-JOB-01, P1-PLAT-02, P0-DEV-01 |  |
| P1-JOB-03 | Read a job and stream its progress over SSE | backend | todo | P1-JOB-02, P1-AUTH-05 |  |

### llm (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-LLM-01 | Migrate llm_providers, llm_settings and llm_usage | data | todo | P1-PROJ-01 |  |
| P1-LLM-02 | Build the LLM gateway core with the fake provider | ai | todo | P1-LLM-01, P1-PLAT-06, P1-JOB-02 |  |
| P1-LLM-03 | Add the Anthropic and OpenAI adapters | ai | todo | P1-LLM-02 |  |
| P1-LLM-04 | Add the Azure OpenAI and Google Vertex AI adapters | ai | todo | P1-LLM-03 |  |
| P1-LLM-05 | Add, test and remove provider keys | backend | todo | P1-LLM-04, P1-AUTH-05, P1-AUDIT-02, P1-PLAT-06 |  |
| P1-LLM-06 | Read and update model settings, budget and data handling | backend | todo | P1-LLM-05 |  |

### llm-admin (0 / 2)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-ADMIN-01 | Build the LLM providers screen: provider cards and key flows | frontend | todo | P1-SHELL-03, P1-LLM-05 |  |
| P1-ADMIN-02 | Build the models, spend and data-handling panels, and the admin journey | frontend | todo | P1-ADMIN-01, P1-LLM-06 |  |

### platform (0 / 8)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-PLAT-01 | Validate every setting at start-up with pydantic-settings | backend | todo | P0-REPO-03 |  |
| P1-PLAT-02 | Open one transaction per request with SET LOCAL app.workspace_id | backend | todo | P0-DEV-03, P1-PLAT-01 |  |
| P1-PLAT-03 | Return RFC 9457 problem JSON with request IDs and CORS | backend | todo | P1-PLAT-01 |  |
| P1-PLAT-04 | Add structured logs, OpenTelemetry and Sentry hooks | backend | todo | P1-PLAT-03 |  |
| P1-PLAT-05 | Rate-limit by user and IP and honour Idempotency-Key | backend | todo | P1-PLAT-03 |  |
| P1-PLAT-06 | Encrypt provider keys with a per-workspace data key | backend | todo | P1-PLAT-01 |  |
| P1-PLAT-07 | Add the S3 storage module with per-workspace prefixes | backend | todo | P1-PLAT-01 |  |
| P1-PLAT-08 | Add the cross-tenant harness and readiness check | test | todo | P1-PLAT-02, P1-AUTH-05 |  |

### projects (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-PROJ-01 | Migrate projects and project members with RLS | data | todo | P1-WS-01 |  |
| P1-PROJ-02 | List, create and read projects | backend | todo | P1-PROJ-01, P1-AUTH-05, P1-AUDIT-02 |  |
| P1-PROJ-03 | Update a project and manage project members | backend | todo | P1-PROJ-02 |  |

### web-shell (0 / 5)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-SHELL-01 | Set up the web app foundation: providers, tokens and themes | frontend | todo | P0-REPO-04 |  |
| P1-SHELL-02 | Add the typed API client, query keys and CSRF refresh handling | frontend | todo | P1-SHELL-01, P1-AUTH-01 |  |
| P1-SHELL-03 | Build the shell, route guards and shared data states | frontend | todo | P1-SHELL-02, P1-AUTH-04 |  |
| P1-SHELL-04 | Build the sign-in screen and the OIDC callback route | frontend | todo | P1-SHELL-03, P1-AUTH-02, P1-AUTH-03 |  |
| P1-SHELL-05 | Add the SSE client, job progress hook and toasts | frontend | todo | P1-SHELL-02, P1-JOB-03 |  |

### workspaces (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P1-WS-01 | Migrate workspaces, users and memberships with RLS | data | todo | P0-DEV-03, P1-PLAT-02 |  |
| P1-WS-02 | Get and rename a workspace | backend | todo | P1-WS-01, P1-AUTH-05 |  |
| P1-WS-03 | Invite, list, change and remove workspace members | backend | todo | P1-WS-01, P1-AUTH-05, P1-AUDIT-02, P1-AUTH-02 |  |

## Phase 2 · Inputs and Product Definition

### chat (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-CHAT-01 | Migrate chat_sessions and chat_turns | data | todo | P2-SKL-01, P1-PROJ-01 |  |
| P2-CHAT-02 | Open, read and close chat sessions | backend | todo | P2-CHAT-01, P2-SKL-02, P1-AUTH-05 |  |
| P2-CHAT-03 | Accept a user turn and queue the assistant reply | backend | todo | P2-CHAT-02, P1-LLM-02, P1-PLAT-05 |  |
| P2-CHAT-04 | Stream assistant tokens, options and decisions over SSE | backend | todo | P2-CHAT-03, P1-JOB-03 |  |
| P2-CHAT-05 | Run the clarification chat: gaps first, one question per turn | ai | todo | P2-CHAT-04, P2-SRC-10, P2-SKL-02 |  |
| P2-CHAT-06 | Build the ChatDrawer component | frontend | todo | P1-SHELL-05, P2-CHAT-04 |  |

### overview (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-OVW-01 | Aggregate the project overview: stages, open items and activity | backend | todo | P2-QST-04, P2-PD-06, P2-SRC-11 |  |
| P2-OVW-02 | Build the Projects screen | frontend | todo | P1-SHELL-03, P1-PROJ-02 |  |
| P2-OVW-03 | Build the Overview screen | frontend | todo | P2-OVW-01, P2-OVW-02 |  |

### product-definition (0 / 11)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-PD-01 | Migrate documents and document_versions | data | todo | P2-SKL-01, P1-PROJ-01 |  |
| P2-PD-02 | List documents and read their versions | backend | todo | P2-PD-01, P1-AUTH-05 |  |
| P2-PD-03 | Start document generation as a job | backend | todo | P2-PD-02, P1-JOB-02, P1-PLAT-05 |  |
| P2-PD-04 | Generate the Human PD and the AI PD with checks | ai | todo | P2-PD-03, P2-SRC-10, P2-CHAT-05 |  |
| P2-PD-05 | Build the requirement register with stable IDs | ai | todo | P2-PD-04, P2-REQ-01, P2-SKL-02 |  |
| P2-PD-06 | Approve a PD version and unlock the next stage | backend | todo | P2-PD-02, P2-REQ-02, P1-AUDIT-02 |  |
| P2-PD-07 | Export the PD as Markdown, DOCX or PDF, whole or by capability | backend | todo | P2-PD-02, P1-PLAT-07 |  |
| P2-PD-08 | Build the Product definition screen: Human PD, section review and revisions | frontend | todo | P1-SHELL-03, P2-PD-02, P2-PD-03, P2-CHAT-06 |  |
| P2-PD-09 | Build the Detailed AI PD and Requirement register tabs | frontend | todo | P2-PD-08, P2-REQ-02 |  |
| P2-PD-10 | Build the export dialog and the approve flow | frontend | todo | P2-PD-09, P2-PD-06, P2-PD-07 |  |
| P2-PD-11 | Journey: from sources to an approved PD | test | todo | P2-PD-10, P2-QST-06, P2-OVW-02, P2-REQ-04 |  |

### questions (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-QST-01 | Migrate the questions table | data | todo | P2-SRC-01, P2-CHAT-01 |  |
| P2-QST-02 | Extract open questions from indexed sources with citations | ai | todo | P2-QST-01, P2-SRC-10, P2-SKL-02 |  |
| P2-QST-03 | List open questions with their sources | backend | todo | P2-QST-02, P1-AUTH-05 |  |
| P2-QST-04 | Answer or defer a question with its chat turn | backend | todo | P2-QST-03, P2-CHAT-02, P1-AUDIT-02 |  |
| P2-QST-05 | Build the open-question list and the defer dialog | frontend | todo | P2-SRC-12, P2-QST-03, P2-QST-04 |  |
| P2-QST-06 | Build the Answer and Answer all chat flows | frontend | todo | P2-QST-05, P2-CHAT-06 |  |

### requirements (0 / 4)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-REQ-01 | Migrate requirements and trace_links | data | todo | P2-PD-01 |  |
| P2-REQ-02 | List the register and read one requirement with its trace and history | backend | todo | P2-REQ-01, P2-PD-05 |  |
| P2-REQ-03 | Turn citations into trace links and enforce source links | ai | todo | P2-PD-05, P2-REQ-01 |  |
| P2-REQ-04 | Build the Requirement detail screen | frontend | todo | P2-REQ-02, P2-PD-08 |  |

### skills-seed (0 / 2)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-SKL-01 | Migrate skills and skill_versions with the append-only trigger | data | todo | P1-WS-01 |  |
| P2-SKL-02 | Seed the default skills for the Product Definition and question extraction | ai | todo | P2-SKL-01, P1-LLM-02 |  |

### sources (0 / 12)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P2-SRC-01 | Migrate sources and source_chunks with HNSW and full-text indexes | data | todo | P1-PROJ-01 |  |
| P2-SRC-02 | Issue presigned upload tickets with type and size checks | backend | todo | P2-SRC-01, P1-PLAT-07, P1-AUTH-05 |  |
| P2-SRC-03 | Scan uploads with ClamAV and check type by content | backend | todo | P2-SRC-02, P1-JOB-02 |  |
| P2-SRC-04 | Register, list and read sources and start indexing | backend | todo | P2-SRC-03, P1-AUDIT-02 |  |
| P2-SRC-05 | Parse documents into chunks with page locators | ai | todo | P2-SRC-04 |  |
| P2-SRC-06 | Parse transcripts with speaker and time locators | ai | todo | P2-SRC-04 |  |
| P2-SRC-07 | Read whiteboard photos with a vision model | ai | todo | P2-SRC-04, P1-LLM-03 |  |
| P2-SRC-08 | Clone a repository read-only from GitHub, GitLab or Bitbucket | backend | todo | P2-SRC-04, P1-PLAT-06 |  |
| P2-SRC-09 | Index repository structure with tree-sitter | ai | todo | P2-SRC-08, P1-LLM-03 |  |
| P2-SRC-10 | Embed chunks and retrieve with hybrid search and rerank | ai | todo | P2-SRC-05, P1-LLM-03 |  |
| P2-SRC-11 | Remove a source and mark its outputs stale | backend | todo | P2-SRC-04, P2-REQ-01, P1-AUDIT-02 |  |
| P2-SRC-12 | Build the Sources screen: add inputs and the source list | frontend | todo | P1-SHELL-03, P2-SRC-04, P2-SRC-11 |  |

## Phase 3 · Prototype and Spec Pack

### decisions (0 / 5)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P3-DEC-01 | Migrate the decisions table | data | todo | P2-CHAT-01 |  |
| P3-DEC-02 | Run a decision session per Spec Pack document | ai | todo | P3-DEC-01, P2-CHAT-05, P3-SKILL-04 |  |
| P3-DEC-03 | List decisions and change a decision | backend | todo | P3-DEC-01, P1-AUDIT-02 |  |
| P3-DEC-04 | Enforce the generate gate for open blocking decisions | backend | todo | P3-DEC-03, P3-SPEC-03 |  |
| P3-DEC-05 | Build the decision log drawer and the session flow | frontend | todo | P3-DEC-03, P3-SPEC-06, P2-CHAT-06 |  |

### documents (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P3-DOC-01 | Compare two document versions line by line | backend | todo | P2-PD-02 |  |
| P3-DOC-02 | Build the document viewer | frontend | todo | P2-PD-02, P3-SPEC-06 |  |
| P3-DOC-03 | Build the compare view | frontend | todo | P3-DOC-02, P3-DOC-01 |  |

### prototype (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P3-UX-01 | Migrate the prototypes table | data | todo | P2-PD-01 |  |
| P3-UX-02 | Add a prototype by link or HTML upload | backend | todo | P3-UX-01, P2-SRC-02, P1-AUTH-05 |  |
| P3-UX-03 | Extract prototype screens and flows for the Spec Pack | ai | todo | P3-UX-02, P1-LLM-03 |  |
| P3-UX-04 | Read and share the prototype view | backend | todo | P3-UX-02, P1-AUDIT-02 |  |
| P3-UX-05 | Serve prototypes from a sandbox origin with a strict CSP | infra | todo | P3-UX-02, P0-DEV-01 |  |
| P3-UX-06 | Build the UX Prototype screen | frontend | todo | P3-UX-04, P3-UX-05, P1-SHELL-03 |  |

### skills (0 / 6)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P3-SKILL-01 | Create and read skills | backend | todo | P2-SKL-01, P1-AUTH-05 |  |
| P3-SKILL-02 | Save a new skill version and activate it | backend | todo | P3-SKILL-01, P1-AUDIT-02 |  |
| P3-SKILL-03 | Test a skill on a sample before activating it | ai | todo | P3-SKILL-02, P1-LLM-03 |  |
| P3-SKILL-04 | Seed the Spec Pack and artifact skills | ai | todo | P2-SKL-02 |  |
| P3-SKILL-05 | Build the Skills screen: list and editor | frontend | todo | P3-SKILL-01, P3-SKILL-02, P1-SHELL-03 |  |
| P3-SKILL-06 | Build the skill test panel and version diff | frontend | todo | P3-SKILL-05, P3-SKILL-03 |  |

### spec-pack (0 / 7)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P3-SPEC-01 | Migrate spec_pack_revisions and link versions to a revision | data | todo | P2-PD-01, P3-DEC-01 |  |
| P3-SPEC-02 | Generate one Spec Pack document with checks | ai | todo | P3-SPEC-01, P3-DEC-02, P2-SRC-10 |  |
| P3-SPEC-03 | Read the Spec Pack with each document's readiness | backend | todo | P3-SPEC-01, P3-DEC-03 |  |
| P3-SPEC-04 | Start Spec Pack generation and read its jobs | backend | todo | P3-SPEC-03, P3-SPEC-02, P3-DEC-04 |  |
| P3-SPEC-05 | Approve and publish a Spec Pack revision | backend | todo | P3-SPEC-04, P1-AUDIT-02 |  |
| P3-SPEC-06 | Build the Spec Pack screen: six document cards and readiness | frontend | todo | P3-SPEC-03, P1-SHELL-03 |  |
| P3-SPEC-07 | Journey: Spec Pack session to an approved revision | test | todo | P3-SPEC-06, P3-DEC-05, P3-DOC-03, P3-UX-06, P3-SPEC-05 |  |

## Phase 4 · Engineering artifacts and tasks

### agent (0 / 7)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P4-AGENT-01 | Migrate agent_tokens | data | todo | P1-WS-01 |  |
| P4-AGENT-02 | Create, list and revoke agent tokens | backend | todo | P4-AGENT-01, P1-AUTH-05, P1-AUDIT-02 |  |
| P4-AGENT-03 | Authenticate agents with a bearer token and scope | backend | todo | P4-AGENT-02 |  |
| P4-AGENT-04 | Pull a task bundle | backend | todo | P4-AGENT-03, P4-TASK-07 |  |
| P4-AGENT-05 | Receive task status reports from the agent | backend | todo | P4-AGENT-04, P4-TASK-04 |  |
| P4-AGENT-06 | Build the copilot CLI: login, pull and report | backend | todo | P4-AGENT-05 |  |
| P4-AGENT-07 | Journey: artifacts to tasks to an agent building one task | test | todo | P4-AGENT-06, P4-TASK-10, P4-ART-11, P4-TASK-09 |  |

### artifacts (0 / 11)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P4-ART-01 | Migrate artifacts and artifact_versions | data | todo | P3-SPEC-01 |  |
| P4-ART-02 | Build the artifact generation engine and generateArtifacts | backend | todo | P4-ART-01, P3-SPEC-05, P1-JOB-03 |  |
| P4-ART-03 | Generate the OpenAPI contract and the Tables and fields | ai | todo | P4-ART-02 |  |
| P4-ART-04 | Generate the ERD and the Postman collection | ai | todo | P4-ART-03 |  |
| P4-ART-05 | Generate the environment, codebase structure, branching and best practices | ai | todo | P4-ART-03 |  |
| P4-ART-06 | Generate agent skills, integrations, CI and Docker artifacts | ai | todo | P4-ART-05 |  |
| P4-ART-07 | Generate dependencies, router, state, auth and test strategy | ai | todo | P4-ART-05 |  |
| P4-ART-08 | List artifacts, list versions, regenerate one and download as zip | backend | todo | P4-ART-02, P1-PLAT-07 |  |
| P4-ART-09 | Build the Engineering artifacts screen: list, readiness and Create tasks gate | frontend | todo | P4-ART-08, P1-SHELL-03 |  |
| P4-ART-10 | Build the artifact viewer bar and the OpenAPI renderer | frontend | todo | P4-ART-09 |  |
| P4-ART-11 | Build the ERD, tables, pipeline and Postman renderers | frontend | todo | P4-ART-10 |  |

### tasks (0 / 10)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P4-TASK-01 | Migrate tasks, task_dependencies and task_tests | data | todo | P4-ART-01, P2-REQ-01 |  |
| P4-TASK-02 | Generate tasks only when all 17 artifacts are ready | backend | todo | P4-TASK-01, P4-ART-08 |  |
| P4-TASK-03 | Write tasks with artifacts, dependencies and affected modules | ai | todo | P4-TASK-02 |  |
| P4-TASK-04 | Compute the dependency graph and task status | backend | todo | P4-TASK-03 |  |
| P4-TASK-05 | Generate unit and integration tests for every task | ai | todo | P4-TASK-03 |  |
| P4-TASK-06 | List tasks and read one task bundle view | backend | todo | P4-TASK-04, P4-TASK-05 |  |
| P4-TASK-07 | Send ready tasks to the coding agent and update a task | backend | todo | P4-TASK-06, P1-AUDIT-02 |  |
| P4-TASK-08 | Build the Tasks screen: board by module and feature | frontend | todo | P4-TASK-06, P4-ART-09 |  |
| P4-TASK-09 | Build the task detail with unit and integration tests | frontend | todo | P4-TASK-08 |  |
| P4-TASK-10 | Build Send ready tasks, pull commands and CSV export | frontend | todo | P4-TASK-08, P4-TASK-07 |  |

## Phase 5 · Change and traceability

### audit (0 / 1)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P5-AUDIT-01 | List audit events with filters | backend | todo | P1-AUDIT-02 |  |

### change-requests (0 / 10)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P5-CR-01 | Migrate change_requests and cr_impacts | data | todo | P4-TASK-01, P4-ART-01 |  |
| P5-CR-02 | Raise, list and read change requests | backend | todo | P5-CR-01, P1-AUDIT-02 |  |
| P5-CR-03 | Analyse the impact of a change request | ai | todo | P5-CR-02, P4-TASK-06, P2-REQ-03 |  |
| P5-CR-04 | Read the impact of a change request | backend | todo | P5-CR-03 |  |
| P5-CR-05 | Approve or reject a change request | backend | todo | P5-CR-04, P1-AUDIT-02 |  |
| P5-CR-06 | Apply an approved change: new versions and rework flags | ai | todo | P5-CR-05, P3-SPEC-04, P4-TASK-04 |  |
| P5-CR-07 | Let the coding agent raise a change request | backend | todo | P5-CR-02, P4-AGENT-03 |  |
| P5-CR-08 | Build the Change requests screen: list and impact panel | frontend | todo | P5-CR-04, P1-SHELL-03 |  |
| P5-CR-09 | Build the decision panel, raise dialog and lifecycle | frontend | todo | P5-CR-08, P5-CR-05 |  |
| P5-CR-10 | Journey: change request from raise to applied | test | todo | P5-CR-09, P5-CR-06, P5-TRACE-04 |  |

### evaluation (0 / 2)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P5-EVAL-01 | Build the golden-project evaluation harness | test | todo | P2-PD-05, P3-SPEC-02, P4-TASK-03 |  |
| P5-EVAL-02 | Add metrics, a judge model and the release gate to CI | infra | todo | P5-EVAL-01, P0-CI-04 |  |

### traceability (0 / 4)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P5-TRACE-01 | Read the trace matrix with gap filters | backend | todo | P4-TASK-06, P2-REQ-02 |  |
| P5-TRACE-02 | Check for dangling trace links every night | backend | todo | P5-TRACE-01, P1-JOB-03 |  |
| P5-TRACE-03 | Build the Traceability screen: matrix and gap filter | frontend | todo | P5-TRACE-01, P1-SHELL-03 |  |
| P5-TRACE-04 | Link tests to requirements for the release gate | test | todo | P5-TRACE-01, P4-TASK-05 |  |

### usage (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P5-USAGE-01 | Read LLM usage and cost per project and provider | backend | todo | P1-LLM-05, P1-AUTH-05 |  |
| P5-USAGE-02 | Alert at 80% and 100% of the workspace budget | backend | todo | P5-USAGE-01 |  |
| P5-USAGE-03 | Show usage on the LLM providers screen | frontend | todo | P5-USAGE-01, P1-ADMIN-02 |  |

## Phase 6 · Hardening and release

### accessibility (0 / 2)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P6-A11Y-01 | Sweep every screen with axe and fix the findings | test | todo | P5-TRACE-03, P5-CR-09, P4-TASK-10, P3-SKILL-06, P5-USAGE-03 |  |
| P6-A11Y-02 | Test keyboard paths and reduced motion on the main journeys | test | todo | P6-A11Y-01 |  |

### operations (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P6-OPS-01 | Provision production with Terraform | infra | todo | P0-DEV-03, P5-EVAL-02, P3-UX-05 |  |
| P6-OPS-02 | Add alerts, dashboards and runbooks | infra | todo | P6-OPS-01, P1-PLAT-05 |  |
| P6-OPS-03 | Rehearse failover and restore | infra | todo | P6-OPS-02 |  |

### performance (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P6-PERF-01 | Load-test the API with k6 at 200 virtual users | test | todo | P5-TRACE-01, P5-CR-04, P4-TASK-06 |  |
| P6-PERF-02 | Check screen load time and bundle size | test | todo | P5-TRACE-03, P5-CR-08, P4-TASK-08 |  |
| P6-PERF-03 | Measure generation time against the targets | test | todo | P4-ART-07, P3-SPEC-02 |  |

### release (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P6-REL-01 | Close the release checklist and the open ADRs | test | todo | P6-SEC-01, P6-SEC-03, P6-A11Y-02, P6-PERF-01, P6-PERF-02, P6-PERF-03, P6-OPS-03 |  |
| P6-REL-02 | Write the release notes and sync the docs | infra | todo | P6-REL-01 |  |
| P6-REL-03 | Tag v1.0.0 with manual approval | infra | todo | P6-REL-02, P6-OPS-01 |  |

### security (0 / 3)

| Task | Title | Area | Status | Depends on | Updated |
| --- | --- | --- | --- | --- | --- |
| P6-SEC-01 | Run the security review against the TDD controls | test | todo | P5-CR-07, P4-AGENT-03, P3-UX-05 |  |
| P6-SEC-02 | Fuzz uploads and test prompt-injection cases | test | todo | P2-SRC-05, P2-CHAT-05, P2-SRC-03 |  |
| P6-SEC-03 | Decide the PyMuPDF licence and finish secret scanning | infra | todo | P2-SRC-05, P0-CI-03 |  |

## Recent changes

| When (UTC) | Task | Change | By | Note |
| --- | --- | --- | --- | --- |
| 2026-12-20 12:32 | P0-CI-05 | in_progress → done | codex | All four scenarios verified locally: dry-run plans for three environments, rejected invalid or non-dry-run requests, correct production GitHub environment binding, and clean actionlint on backend, frontend, and deploy workflows. Production required reviewers need hosted configuration. No cloud calls, remote, PR, or deployment. |
| 2026-12-20 12:31 | P0-CI-05 | todo → in_progress | codex |  |
| 2026-12-20 12:30 | P0-CI-04 | in_progress → done | codex | Collection regeneration is byte-identical (87 requests, 19 folders). A new-operation fixture fails drift check, all test scripts compile, and all three environments retain secret markers. Newman passed both health assertions on Compose and live RLS check passed. Authenticated routes await later phases. Remote and PR deferred. |
| 2026-12-20 12:26 | P0-CI-04 | todo → in_progress | codex |  |
| 2026-12-20 12:24 | P0-CI-03 | in_progress → done | codex | Verified lint, formatting, typecheck, unit coverage, clean install, API drift, production build, Playwright/axe on Compose, audit, and licence gate. Actual bundle 43.7 KiB gzip, oversized 402.2 KiB fixture rejected. Secret-looking VITE name and stale generated types rejected. CI excludes generated declarations from Prettier and Playwright specs from Vitest. Remote and PR deferred. |
| 2026-12-20 12:20 | P0-CI-03 | todo → in_progress | codex |  |
| 2026-12-20 12:17 | P0-CI-02 | in_progress → done | codex | Local export and contract comparison, Spectral, oasdiff, and all four scenarios verified. Clean-checkout unit gate passed with 96% changed-line coverage. The local scaffold contract commit stood in for origin/main; the rollout flag allows Phase 0 to omit unimplemented operations. Remote and PR deferred. |
| 2026-12-20 10:26 | P0-CI-02 | todo → in_progress | codex |  |
| 2026-12-20 10:20 | P0-CI-01 | in_progress → done | codex | Verified locally: workflow lint, Ruff, mypy, 12 unit tests, 96% changed-line coverage, Compose migrations and RLS, PDF round trip, pip-audit, licence gate, and Trivy with no high/critical fixable findings. Default Compose stack healthy. Remote and PR deferred. |
| 2026-12-20 10:20 | P0-CI-01 | blocked → in_progress | codex | User chose pypdf for the PDF dependency. Rebuilt runtime with pip and its vendored setuptools removed. |
| 2026-12-20 09:59 | P0-CI-01 | in_progress → blocked | codex | Workflow and checker implemented in ca635ec. Actionlint, Ruff, mypy, 12 unit tests, 96% changed-line coverage, Compose migration and RLS probes, and pip-audit passed. Security gate blocked by PyMuPDF 2.2 licence policy (OP-06) and Trivy HIGH CVE-2025-47273 in setuptools 70.3.0 vendored by locked pip 26.3.1. |
| 2026-12-20 09:53 | P0-CI-01 | todo → in_progress | codex |  |
| 2026-12-20 09:43 | P0-DEV-03 | in_progress → done | codex | Verified upgrade, downgrade, re-upgrade on Compose PostgreSQL 16 and left 0001_baseline applied. Verified extensions, UUIDv7 time order, trigger functions, RLS template, and restricted app role. Cluster-wide role persists across database-local downgrades. Remote and PR deferred. |
| 2026-12-20 09:42 | P0-DEV-03 | todo → in_progress | codex |  |
| 2026-12-20 09:37 | P0-DEV-02 | in_progress → done | codex | All four acceptance scenarios passed. make seed twice, migrate, test-api, and test-web verified against the running Compose stack. Postman generator and Playwright journeys are later tasks. PR and merge deferred. |
