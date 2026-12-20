# Engineering Co-Pilot · Build plan

Plan version 1 · 2026-12-18 · generated from the handover pack as supplied in `Engineering-CoPilot-Handover/`

This plan has **183 tasks** in 7 phases (0 to 6) and 37 module groups. Each task is one Gherkin `.feature` file in `plan/tasks/phase-N-*/` with one area, one branch and one PR (about a day). Read a task top to bottom: the story, the `# docs:` it comes from, the `# paths:` it may touch, then the scenarios, which become the tests one to one. Progress is tracked only through `task_status.py` in `plan/task-status.json`, shown in `plan/TASK_STATUS.md`. No application code has been written; the plan is waiting for approval.

## Phases and gates

| Phase | Name | Tasks | Modules | Gate (criteria) |
| --- | --- | --- | --- | --- |
| 0 | Setup | 12 | CI, DEV, REPO | **G0:** CI green on `develop` with empty apps; `docker compose up` healthy; empty Alembic baseline applies and rolls back; `openapi.yaml` lints clean |
| 1 | Foundation | 38 | ADMIN, AUDIT, AUTH, JOB, LLM, PLAT, PROJ, SHELL, WS | **G1:** AC-15; cross-tenant test passes for every phase-1 operation; magic-link sign-in end to end (Playwright); provider keys stored encrypted and tested; NFR-01, 02, 04, 05 checks pass |
| 2 | Inputs and Product Definition | 44 | CHAT, OVW, PD, QST, REQ, SKL, SRC | **G2:** AC-01 to AC-06; "Sources to PD" journey passes; on the seeded Trackonomy project every register requirement has a source link (100%) |
| 3 | Prototype and Spec Pack | 27 | DEC, DOC, SKILL, SPEC, UX | **G3:** AC-07, 08, 09; "Spec Pack session" journey passes; Spec Pack r1 approved on the seed; sandbox test shows a prototype cannot read app cookies or call the API |
| 4 | Artifacts and tasks | 28 | AGENT, ART, TASK | **G4:** AC-10, 11, 12; "Artifacts to tasks" journey passes; an agent pulls one task with the CLI, reports Implemented, and the dependent task moves to Ready |
| 5 | Change and trace | 20 | AUDIT, CR, EVAL, TRACE, USAGE | **G5:** AC-13, 14; "Change request" journey passes; every Must requirement on the seed traces to a test; evaluation harness runs in CI on skill changes |
| 6 | Hardening and release | 14 | A11Y, OPS, PERF, REL, SEC | **G6:** NFR targets met (table below); security review closed; failover and restore drills pass; `v1.0.0` deployed with manual approval |

No task of phase N+1 starts before gate G(N) has passed (`task_status.py gate N --evidence ...`).

### G0 local verification

**Gate status — Pending hosted CI on `develop`.** All 12 Phase 0 tasks are locally complete. Final local verification passed at commit `c8991b9`, which includes all five review fixes. The earlier local replay was at `0009386`.

| Check | Local evidence |
| --- | --- |
| Compose readiness | `docker compose up -d --no-build --wait` passed. Both initialization jobs exited successfully, Celery replied, and all three MinIO buckets were present. |
| Alembic baseline | Upgrade, downgrade to base, and re-upgrade passed in a disposable Compose PostgreSQL 16 database. Downgrade removed the baseline extensions and functions. The running database stayed at `0001_baseline`. |
| OpenAPI contract | Spectral reported zero warnings or errors. FastAPI export comparison, oasdiff against the local scaffold baseline `0566df9`, and Postman drift checks passed. |
| Backend CI replay | Ruff and mypy passed. All 21 unit tests passed with 96% changed-line coverage against local `develop`. The live RLS and Newman health checks and the dependency and license checks passed. The runtime image built from the clean checkout passed Trivy with zero fixable high or critical findings and zero reported secrets. |
| Frontend CI replay | Clean install, lint, formatting, type-checking, generated API drift, Vitest, and dependency and license checks passed. Containerized Playwright and axe passed against Compose from a clean archive without host packages. The production bundle measured 43.7 KiB gzip against a 350 KiB budget. |

#### Phase 0 review follow-up

The five review fixes are in `ad12f61` and `cba79e3`. The affected checks were rerun locally.

| Fix | Local evidence |
| --- | --- |
| Replace the retired Trivy Action reference | The backend workflow pins the patched v0.36.0 action by commit SHA and selects Trivy v0.77.0. The local v0.77.0 replay found zero fixable high or critical vulnerabilities and zero reported secrets in the backend runtime image. |
| Track the gate utility | A clean checkout ran plan validation with zero errors or warnings. The tracker rejected an attempt to start Phase 1 while G0 was pending. |
| Report required checks on every PR | Both workflows have summary jobs. Local fixtures covered docs-only changes, changes specific to each app, shared Compose changes, OpenAPI changes, and pushes. Shared Compose changes select both workflows. Irrelevant PRs still report a successful summary, and failed relevant checks fail their summary. Pushes to `develop` and `main` run both full workflows. |
| Fix the default frontend commands | Plain `npm test` selects unit tests only. Plain `npm run format` excludes generated API declarations. Both passed, along with lint, type-checking, API drift, and `make test-web`. |
| Make Compose Playwright self-contained | `make e2e` installed locked dependencies in a container-only volume and reached the web service through its loopback address. The Playwright and axe smoke test passed from a clean checkout without host packages. |

The final replay confirmed that both required summaries handle relevant and irrelevant changes and propagate failures. All three workflows passed `actionlint`, and the diff passed `git diff --check`. Deployment scripts passed dry-run checks for dev, staging, and production. No local blockers were identified.

Require **Backend required checks** and **Frontend required checks** in branch protection. Both summaries report on every PR. The underlying jobs run when relevant inputs change.

Before Phase 1 starts, verify both hosted workflows and both required summaries pass on the same `develop` commit with the Phase 0 changes included. Use the hosted run links and commit SHA as evidence when marking G0 passed in the tracker. The Git remote, PR creation, and deployment remain deferred.

## Module map

| Phase | Module (code) | Tasks | Backend | Frontend | Data | AI | Infra | Test | Features touched |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | ci (CI) | 5 | · | · | · | · | 5 | · | platform, release |
| 0 | dev-env (DEV) | 3 | · | · | 1 | · | 2 | · | platform |
| 0 | repo (REPO) | 4 | 1 | · | · | · | 3 | · | platform |
| 1 | llm-admin (ADMIN) | 2 | · | 2 | · | · | · | · | configure-llm-providers |
| 1 | audit (AUDIT) | 2 | 1 | · | 1 | · | · | · | platform |
| 1 | auth (AUTH) | 6 | 5 | · | · | · | · | 1 | sign-in |
| 1 | jobs (JOB) | 3 | 1 | · | 1 | 1 | · | · | platform |
| 1 | llm (LLM) | 6 | 2 | · | 1 | 3 | · | · | configure-llm-providers |
| 1 | platform (PLAT) | 8 | 7 | · | · | · | · | 1 | platform |
| 1 | projects (PROJ) | 3 | 2 | · | 1 | · | · | · | manage-projects |
| 1 | web-shell (SHELL) | 5 | · | 5 | · | · | · | · | platform, sign-in |
| 1 | workspaces (WS) | 3 | 2 | · | 1 | · | · | · | workspace-admin |
| 2 | chat (CHAT) | 6 | 3 | 1 | 1 | 1 | · | · | answer-open-questions, generate-pd |
| 2 | overview (OVW) | 3 | 1 | 2 | · | · | · | · | manage-projects |
| 2 | product-definition (PD) | 11 | 4 | 3 | 1 | 2 | · | 1 | export-pd, generate-pd, review-and-approve-pd |
| 2 | questions (QST) | 6 | 2 | 2 | 1 | 1 | · | · | answer-open-questions |
| 2 | requirements (REQ) | 4 | 1 | 1 | 1 | 1 | · | · | generate-pd, review-and-approve-pd |
| 2 | skills-seed (SKL) | 2 | · | · | 1 | 1 | · | · | configure-skills |
| 2 | sources (SRC) | 12 | 5 | 1 | 1 | 5 | · | · | add-sources |
| 3 | decisions (DEC) | 5 | 2 | 1 | 1 | 1 | · | · | spec-pack-sessions |
| 3 | documents (DOC) | 3 | 1 | 2 | · | · | · | · | compare-versions |
| 3 | skills (SKILL) | 6 | 2 | 2 | · | 2 | · | · | configure-skills |
| 3 | spec-pack (SPEC) | 7 | 3 | 1 | 1 | 1 | · | 1 | generate-spec-pack |
| 3 | prototype (UX) | 6 | 2 | 1 | 1 | 1 | 1 | · | review-prototype |
| 4 | agent (AGENT) | 7 | 5 | · | 1 | · | · | 1 | run-coding-agent |
| 4 | artifacts (ART) | 11 | 2 | 3 | 1 | 5 | · | · | generate-artifacts |
| 4 | tasks (TASK) | 10 | 4 | 3 | 1 | 2 | · | · | create-tasks, send-tasks-to-agent |
| 5 | audit (AUDIT) | 1 | 1 | · | · | · | · | · | audit-log |
| 5 | change-requests (CR) | 10 | 4 | 2 | 1 | 2 | · | 1 | change-requests |
| 5 | evaluation (EVAL) | 2 | · | · | · | · | 1 | 1 | evaluate-ai |
| 5 | traceability (TRACE) | 4 | 2 | 1 | · | · | · | 1 | traceability |
| 5 | usage (USAGE) | 3 | 2 | 1 | · | · | · | · | track-usage |
| 6 | accessibility (A11Y) | 2 | · | · | · | · | · | 2 | meet-accessibility |
| 6 | operations (OPS) | 3 | · | · | · | · | 3 | · | operate-in-production |
| 6 | performance (PERF) | 3 | · | · | · | · | · | 3 | meet-performance-targets |
| 6 | release (REL) | 3 | · | · | · | · | 2 | 1 | release-v1 |
| 6 | security (SEC) | 3 | · | · | · | · | 1 | 2 | harden-security |

Totals by area: backend 67, frontend 34, data 19, ai 29, infra 18, test 16. Sizes: 41 S, 141 M, 1 L (P6-OPS-01, reason in its `# why-large:`).

## Feature map

| Feature | Tasks (in order) | First usable at the end of phase |
| --- | --- | --- |
| release | P0-CI-05 | 0 |
| configure-llm-providers | P1-ADMIN-01, P1-ADMIN-02, P1-LLM-01, P1-LLM-02, P1-LLM-03, P1-LLM-04, P1-LLM-05, P1-LLM-06 | 1 |
| platform | P0-CI-01, P0-CI-02, P0-CI-03, P0-CI-04, P0-DEV-01, P0-DEV-02, P0-DEV-03, P0-REPO-01, P0-REPO-02, P0-REPO-03, P0-REPO-04, P1-AUDIT-01, P1-AUDIT-02, P1-JOB-01, P1-JOB-02, P1-JOB-03, P1-PLAT-01, P1-PLAT-02, P1-PLAT-03, P1-PLAT-04, P1-PLAT-05, P1-PLAT-06, P1-PLAT-07, P1-PLAT-08, P1-SHELL-01, P1-SHELL-02, P1-SHELL-03, P1-SHELL-05 | 1 |
| sign-in | P1-AUTH-01, P1-AUTH-02, P1-AUTH-03, P1-AUTH-04, P1-AUTH-05, P1-AUTH-06, P1-SHELL-04 | 1 |
| workspace-admin | P1-WS-01, P1-WS-02, P1-WS-03 | 1 |
| add-sources | P2-SRC-01, P2-SRC-02, P2-SRC-03, P2-SRC-04, P2-SRC-05, P2-SRC-06, P2-SRC-07, P2-SRC-08, P2-SRC-09, P2-SRC-10, P2-SRC-11, P2-SRC-12 | 2 |
| answer-open-questions | P2-CHAT-01, P2-CHAT-06, P2-QST-01, P2-QST-02, P2-QST-03, P2-QST-04, P2-QST-05, P2-QST-06 | 2 |
| export-pd | P2-PD-07, P2-PD-10 | 2 |
| generate-pd | P2-CHAT-02, P2-CHAT-03, P2-CHAT-04, P2-CHAT-05, P2-PD-01, P2-PD-03, P2-PD-04, P2-PD-05, P2-PD-11, P2-REQ-01, P2-REQ-03 | 2 |
| manage-projects | P1-PROJ-01, P1-PROJ-02, P1-PROJ-03, P2-OVW-01, P2-OVW-02, P2-OVW-03 | 2 |
| review-and-approve-pd | P2-PD-02, P2-PD-06, P2-PD-08, P2-PD-09, P2-REQ-02, P2-REQ-04 | 2 |
| compare-versions | P3-DOC-01, P3-DOC-02, P3-DOC-03 | 3 |
| configure-skills | P2-SKL-01, P2-SKL-02, P3-SKILL-01, P3-SKILL-02, P3-SKILL-03, P3-SKILL-04, P3-SKILL-05, P3-SKILL-06 | 3 |
| generate-spec-pack | P3-SPEC-01, P3-SPEC-02, P3-SPEC-03, P3-SPEC-04, P3-SPEC-05, P3-SPEC-06, P3-SPEC-07 | 3 |
| review-prototype | P3-UX-01, P3-UX-02, P3-UX-03, P3-UX-04, P3-UX-05, P3-UX-06 | 3 |
| spec-pack-sessions | P3-DEC-01, P3-DEC-02, P3-DEC-03, P3-DEC-04, P3-DEC-05 | 3 |
| create-tasks | P4-TASK-01, P4-TASK-02, P4-TASK-03, P4-TASK-04, P4-TASK-05, P4-TASK-06, P4-TASK-08, P4-TASK-09 | 4 |
| generate-artifacts | P4-ART-01, P4-ART-02, P4-ART-03, P4-ART-04, P4-ART-05, P4-ART-06, P4-ART-07, P4-ART-08, P4-ART-09, P4-ART-10, P4-ART-11 | 4 |
| run-coding-agent | P4-AGENT-01, P4-AGENT-02, P4-AGENT-03, P4-AGENT-04, P4-AGENT-05, P4-AGENT-06, P4-AGENT-07 | 4 |
| send-tasks-to-agent | P4-TASK-07, P4-TASK-10 | 4 |
| audit-log | P5-AUDIT-01 | 5 |
| change-requests | P5-CR-01, P5-CR-02, P5-CR-03, P5-CR-04, P5-CR-05, P5-CR-06, P5-CR-07, P5-CR-08, P5-CR-09, P5-CR-10 | 5 |
| evaluate-ai | P5-EVAL-01, P5-EVAL-02 | 5 |
| traceability | P5-TRACE-01, P5-TRACE-02, P5-TRACE-03, P5-TRACE-04 | 5 |
| track-usage | P5-USAGE-01, P5-USAGE-02, P5-USAGE-03 | 5 |
| harden-security | P6-SEC-01, P6-SEC-02, P6-SEC-03 | 6 |
| meet-accessibility | P6-A11Y-01, P6-A11Y-02 | 6 |
| meet-performance-targets | P6-PERF-01, P6-PERF-02, P6-PERF-03 | 6 |
| operate-in-production | P6-OPS-01, P6-OPS-02, P6-OPS-03 | 6 |
| release-v1 | P6-REL-01, P6-REL-02, P6-REL-03 | 6 |

## Critical path

The longest dependency chain has **33 tasks**:

`P0-REPO-01 → P0-REPO-03 → P0-DEV-03 → P1-PLAT-02 → P1-WS-01 → P1-PROJ-01 → P1-JOB-01 → P1-JOB-02 → P1-LLM-02 → P2-SKL-02 → P2-CHAT-02 → P2-CHAT-03 → P2-CHAT-04 → P2-CHAT-05 → P3-DEC-02 → P3-SPEC-02 → P3-SPEC-04 → P3-SPEC-05 → P4-ART-02 → P4-ART-08 → P4-TASK-02 → P4-TASK-03 → P4-TASK-04 → P4-TASK-06 → P5-CR-03 → P5-CR-04 → P5-CR-08 → P5-CR-09 → P6-A11Y-01 → P6-A11Y-02 → P6-REL-01 → P6-REL-02 → P6-REL-03`

In words: repository and compose → platform and tenancy → workspaces and projects → job runner and LLM gateway → seeded skills → chat sessions, turns, stream and clarification chat → Spec Pack decision session and document generation → Spec Pack approval → artifact engine and listing → task generation, graph and read API → impact analysis and read, Change requests screen and its decision panel → accessibility sweep → release.

What would shorten it: (1) the frontend chains (P5-CR-08, P5-CR-09, P6-A11Y-01) hang off backend tasks; building the screens against MSW mocks (several tasks already say so) lets them run beside the backend; (2) the LLM gateway (P1-LLM-02) and chat stream (P2-CHAT-04) block every AI task, so give them the first and best agent; (3) split P3-SPEC-02 per document if one agent is slow. Phases 2 to 5 each have two or three chains that can run in parallel (for example SRC, QST and REQ in phase 2).

## Coverage

| Item | Total | Covered | Where to look |
| --- | --- | --- | --- |
| Requirements (36 Must / 7 Should / 2 Could) | 45 | 45 | `@req:` tags |
| Non-functional requirements | 12 | 12 | `@nfr:` |
| Acceptance criteria | 15 | 15 | `@ac:` |
| API operations | 87 | 87 | `@api:` in backend and ai tasks |
| Tables | 32 | 32 | `@table:` in data tasks |
| Screens | 13 | 13 | `@screen:` in frontend tasks |

`task_status.py validate` output at publication:

```text
183 tasks (0 retired) in 7 phases: P0=12, P1=38, P2=44, P3=27, P4=28, P5=20, P6=14
Coverage:
  Requirements                          45 / 45
  NFRs                                  12 / 12
  Acceptance criteria                   15 / 15
  API operations (backend/ai tasks)     87 / 87
  Tables (data tasks)                   32 / 32
  Screens (frontend tasks)              13 / 13
0 errors, 0 warnings
```

There are **no warnings**, so no warning needs a reason. Every Should and Could requirement is covered (for example EA-03 in P4-ART-08, LLM-03 in P5-USAGE-01 to 03, SP-06 in P3-SPEC-03 and 06, TK-07 in P4-TASK-10 as CSV only, UX-03 and UX-04 in P3-UX-04 and 06). Coverage of a Should or Could item does not mean the whole prototype behaviour is built; the open points say where it is partial.

The plan has 183 tasks, above the skill's guide of 110 to 170. Reason: 34 frontend tasks (one or more per screen, split by what is visible) and 29 AI tasks (one per pipeline with its own fixtures). Tasks are small on purpose so that each fits a day of review. Merging is cheap if you want fewer.

## Standard definition of done

1. Every scenario in the task has a test with the same name, and all pass.
2. Lint, types and formatting are clean; changed lines are at least 80% covered.
3. For API changes: the contract check passes, and the generated frontend types and the Postman collection are updated.
4. For new tables: the migration has a downgrade and an RLS policy, and `check_rls` passes.
5. For frontend changes: light and dark themes are checked against the prototype screenshot at 1440 px, and axe shows no serious findings.
6. The PR is reviewed and merged into `develop`.
7. `task_status.py done` has been run, and `plan/task-status.json` and `plan/TASK_STATUS.md` are committed with the task.

Project-specific additions: a task that adds an LLM prompt records its fixtures and shows them in the PR (`# done:` says so); a task that adds an LLM call goes through `packages/llm` only.

## NFR targets checked at gate G6

| NFR | Target | How it is checked |
| --- | --- | --- |
| NFR-01 Tenancy | Every row has a workspace ID; RLS blocks cross-workspace reads; files under a per-workspace prefix | Cross-tenant suite on every table and route (P1 gate; again in P6-SEC-01) |
| NFR-02 Secrets | LLM keys and Git tokens envelope-encrypted with KMS; keys write-only | P1-LLM tests, P2-SRC-08, P6-SEC-01, P6-OPS-01 |
| NFR-03 Data use | Sources go only to providers the admin enabled; none used for training | P1-LLM-03 routing tests, P2-SRC-03, P6-SEC-02 |
| NFR-04 Access | OIDC SSO (Google, Microsoft) plus email sign-in; roles per workspace and project | P1-AUTH tests, P4-AGENT-03, P6-SEC-01 |
| NFR-05 Audit | Every approval, generation, CR, key change and export logged with user, time, versions | P1-AUDIT, P5-AUDIT-01 and the audit assertions in each task |
| NFR-06 Versioning | Append-only versions; nothing approved edited in place | Trigger tests in P2-SKL-01, P2-PD-01, P4-ART-01 |
| NFR-07 Performance | Screens p95 < 2 s; reads p95 < 300 ms; writes < 500 ms; k6 at 200 VUs; long jobs stream progress | P6-PERF-01, P6-PERF-02 |
| NFR-08 Generation time | Spec Pack document < 3 min; full artifact set < 15 min | P6-PERF-03 on staging with a real provider |
| NFR-09 Reliability | Retry with backoff and fallback provider; partial output never marked ready | P1-LLM-04/05, per-pipeline check tests, P5-EVAL-01/02 |
| NFR-10 Prototype safety | Sandboxed iframe on a separate origin; no cookies or API | P3-UX-05, P3-SPEC-07, P6-SEC-01 |
| NFR-11 Accessibility | WCAG 2.2 AA; keyboard access; bundle <= 350 KB gzip; 80% changed-line coverage | P6-A11Y-01/02, P6-PERF-02, CI gates |
| NFR-12 Availability | 99.5% monthly web and API; maintenance announced in the app | P6-OPS-02/03 (alerts, failover and restore under 1 h). The in-app maintenance notice has no screen (OP-37) |

The exact wording of each NFR is in `01-Product-Definition.md`; this table follows it as read. Performance, cost and success targets are proposals in the pack, so they need your confirmation (OP-32, OP-33).

## Open points

Differences between a document and the prototype, gaps in the contract, and decisions that belong to you. Nothing here was decided by the planner. "Blocks" lists the tasks that note the point in their `# note:` line.

| ID | Point | Blocks / affects |
| --- | --- | --- |
| OP-01 | `06-AI-pipeline-engineering-agents.md` gives 5 build phases; the skill blueprint uses 7 (adds setup and hardening). The plan follows the blueprint. | All phases |
| OP-02 | ADR-004 (LLM gateway) is Proposed; ADR-003, 005, 006 and 010, 011 are also Proposed. Tasks follow the TDD but a decision is needed before the code is final. | P1-LLM-03, P2-SRC-01 and the packages they use |
| OP-03 | Upload limit: prototype says 200 MB per file; TDD, schema and checks say 100 MB. Plan builds 100 MB. | P2-SRC-02, P2-SRC-12 |
| OP-04 | `schema.sql` needs `pg_uuidv7`; the `pgvector/pgvector:pg16` image does not ship it and RDS does not allow it. | P0-DEV-01, P0-DEV-03, P6-OPS-01 |
| OP-05 | LLM settings are per task type (chat, long_document, vision, code_analysis, embeddings) in PRD and schema; the prototype shows one default and one fallback. Fallback rule: "fails twice in a row" (prototype) vs "after 3 retries" (docs). | P1-LLM-06, P1-ADMIN-02 |
| OP-06 | PyMuPDF is AGPL-3.0. Buy the commercial licence or switch to pypdf. Your decision. | P2-SRC-05, P6-SEC-03 |
| OP-07 | Top-bar search (Ctrl K), Filters, Projects Export, "Needs your review" feed have no API. | P1-SHELL-03, P2-OVW-02 |
| OP-08 | Midnight is not published to npm (`@reckonsys/midnight` is a placeholder). Need the real package or a vendored copy. | P1-SHELL-01 and every frontend task |
| OP-09 | The sign-in screen is not one of the 13 boards. | P1-SHELL-04 |
| OP-10 | Skills: screen shows 11 templates; PRD says one per document template plus one per artifact kind; artifacts screen shows per-kind skills. | P2-SKL-02, P3-SKILL-04 |
| OP-11 | Source removal: prototype dialog shows the item count; PRD says it lists the outputs that go stale. | P2-SRC-11 |
| OP-12 | Source count: Overview says 9, Sources list shows 6. Plan shows the live count. | P2-SRC-12, P2-OVW-03 |
| OP-13 | Answering a question: prototype says it is "saved as a decision"; schema links it to a chat turn only. | P2-QST-04 |
| OP-14 | PD approval is gated by per-section review in the prototype; no table or API for section review or per-requirement approve. | P2-PD-06, P2-PD-08, P2-REQ-04 |
| OP-15 | PD export: PRD and AC-06 require DOCX and PDF; prototype dialog offers Markdown or JSON and a Manifest.md. | P2-PD-07, P2-PD-10 |
| OP-16 | Register shows a "Type" and "Downstream" column; the schema has neither. | P2-PD-09 |
| OP-17 | "Regenerate section" has no API (generateDocument is whole-document). | P2-PD-09 |
| OP-18 | Spec Pack Export and "Hand off to engineering", "Documents generated this month" have no API. | P2-OVW-02, P3-SPEC-06 |
| OP-19 | Prototype share route: TDD says GET `/prototype/{id}/share`; contract has POST `/projects/{id}/prototype/share`. Plan builds the contract. | P3-UX-04 |
| OP-20 | Spec Pack compare: prototype groups by section; API returns a line diff. Client groups lines. | P3-DOC-01 |
| OP-21 | Spec Pack approver: PRD tech lead; contract tech lead and product owner; summary 08 engineering lead and product owner. | P3-SPEC-05 |
| OP-22 | The prototype's example outputs (OpenAPI, ERD, tables, CI) are the Trackonomy product's, not the Co-Pilot's. | P4-ART-11 |
| OP-23 | TK-07 Jira and Linear export has no API; only CSV is planned. | P4-TASK-10 |
| OP-24 | Agent token lifetime: TDD 30 days; schema, auth doc and artifacts up to 90 days. | P4-AGENT-01 |
| OP-25 | No UI for workspace members and invites or for agent tokens although APIs exist. | P4-AGENT-02, P1-WS tasks |
| OP-26 | The `copilot` CLI is not in the repository layout. Assumed `tools/copilot-cli/`. | P4-AGENT-06 |
| OP-27 | CR approval: PRD says owners of the affected documents; prototype shows the panel to the product owner. | P5-CR-05 |
| OP-28 | No agent-specific change-request operation; plan reuses `createChangeRequest` with an agent token. | P5-CR-07 |
| OP-29 | CR lifecycle in the prototype (assessing, implementing, verified, closed) has no API transitions beyond approve and reject. | P5-CR-09 |
| OP-30 | Test marker names for requirement links are an assumption. | P5-TRACE-04 |
| OP-31 | LLM providers board shows no usage panel; usage is added below the provider list. | P5-USAGE-03 |
| OP-32 | Evaluation metrics, thresholds and cost/success targets are proposals. | P5-EVAL-02 |
| OP-33 | Generation-time targets need a real provider on staging; the fake provider gives only a floor. | P6-PERF-03 |
| OP-34 | The 5 open questions in `01-Product-Definition.md` are still open (read them there; they are yours to answer). | Depends on each |
| OP-35 | Doc differences to fix: `pnpm gen:api` in the OpenAPI doc vs npm elsewhere; bundle example skill `sqlalchemy-model` vs `sqlalchemy-model-and-migration`. | P6-REL-02 |
| OP-37 | NFR-12 asks that scheduled maintenance is announced in the app; no screen or API shows such a notice. | P6-OPS-02 |
| OP-36 | Implementation slices have no table (open in the data-hierarchy summary); reviewer "mark section wrong" feedback has no API; Overview PRD status diagram vs schema. | Not planned |

Only parts of the pack were read line by line (see the final report); the light screens, most artifact-renderer states and the full prototype HTML were not opened. Re-check frontend scenarios against the prototype when a task starts.

## Assumptions

1. Migration order: `document_versions.spec_pack_revision_id` is created in P2 without its foreign key; P3-SPEC-01 adds it. Deferrable foreign keys (`skills.active_version_id`, `documents.current_version_id`, `spec_pack_revisions.pd_version_id`, `artifacts.current_version_id`) are added by ALTER, as in `schema.sql`.
2. Skills and `chat_sessions` are created before documents and sources because `chat_sessions.skill_version_id` is NOT NULL.
3. Frontend tasks that need a backend that is not yet merged use MSW mocks and say so in a `# note:`; they are still listed after their backend task in `@depends`.
4. Backend, AI and frontend tasks run against the fake LLM provider; recorded fixtures are reviewed in the PR.
5. Roles in stories come from the Product Definition: workspace admin, product owner, tech lead, engineer, reviewer, and the coding agent.
6. The `copilot` CLI is Python under `tools/copilot-cli/` (OP-26).
7. Frontend tasks on boards 01 to 12 cover the 13 screens; board 08b (Tasks) is a separate screen; sign-in is built in P1-SHELL-04 although it has no board (OP-09).
8. Seed data is the Trackonomy staffing project, with PD r4 approved and r5 draft and Spec Pack r3 published, as in the prototype.
9. Restore time under 1 hour is taken from the TDD; the Product Definition only states 99.5% availability (NFR-12).
10. Pre-release email, billing, SSO and Jira/Linear sync are outside the plan unless the pack lists them.

## How to work the plan

1. `python .claude/skills/copilot-phased-build-plan/scripts/task_status.py next`
2. `… start <ID> --agent <name>`
3. Build test-first from the scenarios; one PR per task.
4. `… done <ID> --commit <sha> --pr <url> --tests-passed <n> --tests-failed 0 --note "<…>"`
5. Commit `plan/task-status.json` and `plan/TASK_STATUS.md` with the task.
