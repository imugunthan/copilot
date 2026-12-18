# Engineering Co-Pilot · OpenAPI spec (API contracts)

Artifact 01 of 17 · generated from Engineering Spec Pack r1 · Dec 18, 2026

The API has **87 operations in 19 groups** under `/v1`. The contract is [`repo/api/openapi.yaml`](repo/api/openapi.yaml) (OpenAPI 3.1). It passes `openapi-spec-validator` and Spectral `spectral:oas` with no errors or warnings. This page is the readable index; the YAML is the source of truth. Backend and frontend both build from it: FastAPI is checked against it in CI, and the frontend client is generated from it with `openapi-typescript`.

## Conventions

| Topic | Rule |
| --- | --- |
| Base URL | `https://api.copilot.reckonsys.com/v1` (prod) · `https://api.staging.copilot.reckonsys.com/v1` · `http://localhost:8000/v1` |
| Auth (browser) | httpOnly cookie `copilot_at` (access JWT, 15 min) and `copilot_rt` (refresh, 30 days, rotated). Every write sends `X-CSRF-Token` from the session. |
| Auth (agents) | `Authorization: Bearer <agent token>`; project-scoped; scopes `agent:read`, `agent:status`. Only `/agent/*` accepts it. |
| Tenancy | The workspace comes from the token, never from the URL or body. An ID from another workspace returns 404, not 403. |
| IDs | UUID v7 in paths. Human codes (PD-REQ-014, TASK-211, CR-007) appear in bodies and in the agent and requirement paths. |
| Pagination | `?cursor=&limit=` (default 50, max 200); responses carry `pageInfo.nextCursor`. |
| Long work | `202 Accepted` with a `Job`; follow `GET /jobs/{jobId}/stream` (SSE: `progress`, `done`, `error`). |
| Chat | `POST /sessions/{id}/turns` returns 202; tokens stream on `GET /sessions/{id}/stream` (SSE: `token`, `options`, `decision`, `done`, `error`; resume with `Last-Event-ID`). |
| Errors | RFC 9457 `application/problem+json` with `type`, `title`, `status`, `detail`, and `errors[]` for field errors. |
| Idempotency | `Idempotency-Key` header accepted on every POST that starts a job; the same key within 24 h returns the first result. |
| Rate limits | 600 requests per minute per user, 60 per minute for magic links per IP; `429` with `Retry-After`. |
| Versioning | Breaking changes go to `/v2`. Additive changes only in `/v1`; CI fails on a breaking diff against `main`. |

## Operations

### Auth

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/auth/oidc/{idp}/start` | Start OIDC sign-in | 302 |  | Public |
| `POST` | `/auth/oidc/callback` | Finish OIDC sign-in | 200 `Session` | 400, 401 | Public |
| `POST` | `/auth/magic-link` | Email a sign-in link | 202 | 429 | Public |
| `POST` | `/auth/magic-link/verify` | Sign in with an emailed link | 200 `Session` | 400, 401 | Public |
| `POST` | `/auth/refresh` | Rotate the refresh token and issue a new access token | 200 `Session` | 401 | Public |
| `POST` | `/auth/switch-workspace` | Issue an access token for another workspace the user belongs to | 200 `Session` | 401, 403, 404 | Project member |
| `POST` | `/auth/logout` | Sign out and revoke the refresh token | 204 | 401 | Project member |
| `GET` | `/me` | Current user and memberships | 200 `Session` | 401 | Project member |

### Workspaces

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/workspaces/{workspaceId}` | Get a workspace | 200 `Workspace` | 401, 404 | Project member |
| `PATCH` | `/workspaces/{workspaceId}` | Rename a workspace | 200 `Workspace` | 401, 403, 404, 422 | workspace admin |
| `GET` | `/workspaces/{workspaceId}/members` | List workspace members | 200 `MemberPage` | 401 | Project member |
| `POST` | `/workspaces/{workspaceId}/members` | Invite a member | 201 `Member` | 401, 403, 409, 422 | workspace admin |
| `PATCH` | `/workspaces/{workspaceId}/members/{userId}` | Change a member role | 200 `Member` | 401, 403, 404, 409 | workspace admin |
| `DELETE` | `/workspaces/{workspaceId}/members/{userId}` | Remove a member | 204 | 401, 403, 404, 409 | workspace admin |

### Projects

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects` | List projects in the workspace | 200 `ProjectPage` | 401 | Project member |
| `POST` | `/projects` | Create a project | 201 `Project` | 401, 422 | Project member |
| `GET` | `/projects/{projectId}` | Get a project | 200 `Project` | 401, 404 | Project member |
| `PATCH` | `/projects/{projectId}` | Update a project | 200 `Project` | 401, 403, 404, 422 | product owner, workspace admin |
| `GET` | `/projects/{projectId}/overview` | Stage progress, open items and activity | 200 `Overview` | 401, 404 | Project member |
| `GET` | `/projects/{projectId}/members` | List project members and roles | 200 | 401 | Project member |
| `PUT` | `/projects/{projectId}/members/{userId}` | Add a member or change their project role | 200 `ProjectMember` | 401, 403, 404 | product owner, workspace admin |

### Sources

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/sources` | List sources | 200 `SourcePage` | 401 | Project member |
| `POST` | `/projects/{projectId}/uploads` | Get a presigned upload URL (sources and prototypes) | 201 `UploadTicket` | 401, 413, 415, 422 | Project member |
| `POST` | `/projects/{projectId}/sources` | Register an uploaded file or link a repository; starts indexing | 202 `SourceAccepted` | 401, 403, 409, 422 | product owner, tech lead |
| `GET` | `/sources/{sourceId}` | Get a source | 200 `Source` | 401, 404 | Project member |
| `DELETE` | `/sources/{sourceId}` | Remove a source; returns outputs that become stale | 200 `SourceRemoved` | 401, 403, 404 | product owner, tech lead |

### Questions

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/questions` | List open questions | 200 `QuestionPage` | 401 | Project member |
| `POST` | `/questions/{questionId}/answer` | Answer a question | 200 `Question` | 401, 404, 409, 422 | Project member |
| `POST` | `/questions/{questionId}/defer` | Defer a question with a reason | 200 `Question` | 401, 404, 409, 422 | Project member |

### Chat sessions

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `POST` | `/projects/{projectId}/sessions` | Open a clarification or decision session | 201 `ChatSession` | 401, 409, 422 | Project member |
| `GET` | `/sessions/{sessionId}` | Get a session with its turns | 200 `ChatSession` | 401, 404 | Project member |
| `POST` | `/sessions/{sessionId}/turns` | Send a user turn; the assistant reply streams | 202 `TurnAccepted` | 401, 404, 409, 422 | Project member |
| `GET` | `/sessions/{sessionId}/stream` | Server-sent events for assistant tokens, options and decisions | 200 SSE | 401, 404 | Project member |
| `POST` | `/sessions/{sessionId}/close` | Close a session | 200 `ChatSession` | 401, 404, 409 | Project member |
| `GET` | `/sessions/{sessionId}/decisions` | Decisions recorded in a session | 200 | 401 | Project member |
| `PATCH` | `/decisions/{decisionId}` | Decide or defer a decision | 200 `Decision` | 401, 403, 404, 422 | tech lead for Spec Pack sessions |

### Requirements

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/requirements` | Requirement register | 200 `RequirementPage` | 401 | Project member |
| `GET` | `/projects/{projectId}/requirements/{code}` | One requirement with its trace and history | 200 `Requirement` | 401, 404 | Project member |

### Documents

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/documents` | PD and Spec Pack documents with status | 200 | 401 | Project member |
| `POST` | `/documents/{documentId}/generate` | Generate a new version | 202 `Job` | 401, 403, 409 | Project member |
| `GET` | `/documents/{documentId}/versions` | All versions, newest first | 200 | 401 | Project member |
| `GET` | `/versions/{versionId}` | One version with Markdown content | 200 `DocumentVersion` | 401, 404 | Project member |
| `GET` | `/versions/{versionId}/compare/{baseVersionId}` | Line diff of two versions of the same document | 200 `VersionCompare` | 401, 404, 422 | Project member |
| `POST` | `/versions/{versionId}/approve` | Approve and lock a version | 200 `DocumentVersion` | 401, 403, 404, 409 | document owner (product owner for PD, tech lead for Spec Pack) |
| `POST` | `/documents/{documentId}/export` | Export as Markdown, DOCX or PDF | 202 `Job` | 401 | Project member |

### Spec Pack

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/spec-pack` | Current revision, documents, manifest and slice readiness | 200 `SpecPack` | 401 | Project member |
| `POST` | `/projects/{projectId}/spec-pack/revisions` | Generate the next Spec Pack revision | 202 `Job` | 401, 403, 409 | tech lead |
| `POST` | `/spec-pack-revisions/{revisionId}/approve` | Publish a Spec Pack revision | 200 `SpecPack` | 401, 403, 404, 409 | tech lead and product owner |

### UX Prototype

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/prototype` | Current prototype version | 200 `Prototype` | 401, 404 | Project member |
| `POST` | `/projects/{projectId}/prototype` | Add a prototype link or a new HTML version | 201 `Prototype` | 401, 403, 422 | product owner |
| `POST` | `/projects/{projectId}/prototype/share` | Create a signed share link | 201 `ShareLink` | 401 | Project member |

### Engineering artifacts

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/artifacts` | The 17 artifacts with status | 200 | 401 | Project member |
| `POST` | `/projects/{projectId}/artifacts/generate` | Generate chosen or missing artifacts | 202 `Job` | 401, 403, 409 | tech lead |
| `GET` | `/artifacts/{artifactId}/versions` | Versions of one artifact | 200 | 401 | Project member |
| `POST` | `/artifacts/{artifactId}/regenerate` | Regenerate one artifact | 202 `Job` | 401, 403, 404 | tech lead |
| `GET` | `/projects/{projectId}/artifacts.zip` | Download every ready artifact as a zip | 302 | 401 | Project member |

### Tasks

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `POST` | `/projects/{projectId}/tasks/generate` | Create tasks from the complete artifact set | 202 `Job` | 401, 403, 409 | tech lead |
| `GET` | `/projects/{projectId}/tasks` | Tasks grouped by module or feature | 200 | 401 | Project member |
| `GET` | `/tasks/{taskId}` | One task with tests and dependencies | 200 `Task` | 401, 404 | Project member |
| `POST` | `/projects/{projectId}/tasks/send` | Send tasks to the coding agent queue | 200 `TaskSendResult` | 401, 403, 422 | Project member |
| `PATCH` | `/tasks/{taskId}` | Mark Done after review, or return to Ready | 200 `Task` | 401, 403, 404, 409 | module owner, tech lead |

### Change requests

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/change-requests` | Change requests, newest first | 200 `ChangeRequestPage` | 401 | Project member |
| `POST` | `/projects/{projectId}/change-requests` | Raise a change request; impact analysis starts | 201 `ChangeRequest` | 401, 422 | Project member |
| `GET` | `/change-requests/{crId}` | One change request | 200 `ChangeRequest` | 401, 404 | Project member |
| `GET` | `/change-requests/{crId}/impact` | Impact on requirements, documents, artifacts, tasks and tests | 200 | 401, 404, 409 | Project member |
| `POST` | `/change-requests/{crId}/decision` | Approve, reject or defer | 200 `ChangeRequest` | 401, 403, 404, 409, 422 | owners of affected documents |

### Traceability

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/trace` | Trace matrix | 200 `TraceRowPage` | 401 | Project member |

### Skills

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/skills` | Skills bound to document templates | 200 | 401 | Project member |
| `POST` | `/skills` | Create a skill | 201 `Skill` | 401, 403, 409, 422 | workspace admin |
| `GET` | `/skills/{skillId}` | A skill with its version history | 200 `Skill` | 401, 404 | Project member |
| `POST` | `/skills/{skillId}/versions` | Save a new version and make it active | 201 `Skill` | 401, 403, 422 | workspace admin |
| `POST` | `/skills/{skillId}/test-run` | Generate a sample from a project without saving | 202 `Job` | 401 | workspace admin |

### LLM providers

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/llm-providers` | Providers and connection status | 200 | 401 | workspace admin |
| `PUT` | `/llm-providers/{provider}` | Test and save a provider key | 200 `LlmProvider` | 401, 403, 422 | workspace admin |
| `DELETE` | `/llm-providers/{provider}` | Remove a provider key | 204 | 401, 403, 409 | workspace admin |
| `POST` | `/llm-providers/{provider}/test` | Test the saved key | 200 `LlmProvider` | 401 | workspace admin |
| `GET` | `/llm-settings` | Default models, fallback, budget and data handling | 200 `LlmSettings` | 401 | workspace admin |
| `PUT` | `/llm-settings` | Update model settings | 200 `LlmSettings` | 401, 403, 422 | workspace admin |
| `GET` | `/usage` | Token use and cost for a month | 200 `Usage` | 401 | workspace admin |

### Jobs

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/jobs/{jobId}` | Job status | 200 `Job` | 401, 404 | Project member |
| `GET` | `/jobs/{jobId}/stream` | Server-sent events with job progress | 200 SSE | 401 | Project member |

### Agent

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/projects/{projectId}/agent-tokens` | Agent tokens for a project | 200 | 401 | tech lead |
| `POST` | `/projects/{projectId}/agent-tokens` | Create an agent token (shown once) | 201 `AgentTokenCreated` | 401 | tech lead |
| `DELETE` | `/agent-tokens/{tokenId}` | Revoke an agent token | 204 | 401 | tech lead |
| `GET` | `/agent/tasks/{taskCode}` | Task bundle for a coding agent | 200 `TaskBundle` | 401, 403, 404, 409 | Agent token |
| `POST` | `/agent/tasks/{taskCode}/status` | Report implementation status and test results | 200 `Task` | 401, 403, 404, 422 | Agent token |

### Audit

| Method | Path | Summary | Success | Errors | Who |
| --- | --- | --- | --- | --- | --- |
| `GET` | `/audit-events` | Audit log for the workspace | 200 `AuditEventPage` | 401 | workspace admin |

## Error responses

| Status | Meaning |
| --- | --- |
| 400 | Bad request |
| 401 | Not signed in or token expired |
| 403 | Role does not allow this action |
| 404 | Not found in this workspace |
| 409 | Conflicts with the current state |
| 413 | File too large |
| 415 | Unsupported file type |
| 422 | Validation failed |
| 429 | Too many requests |

## Example: generate a document and follow the job

```http
POST /v1/documents/0193d6a2-7c41-7b8e-9f0a-3c5d2e1b4a77/generate
X-CSRF-Token: 6b1f…
Idempotency-Key: 7f9e2c4a-gen-tdd-r4

HTTP/1.1 202 Accepted
{"id":"0193d6b0-…","kind":"generate_document","status":"queued","progress":0}

GET /v1/jobs/0193d6b0-…/stream
Accept: text/event-stream

event: progress
data: {"progress":40,"step":"Generating TDD · section 3 of 7"}

event: done
data: {"resultRef":"document_version:0193d6c1-…"}
```

## Schemas

88 schemas are defined under `components.schemas`. The main ones:

| Schema | Used by |
| --- | --- |
| Project, ProjectCreate, Overview | Projects |
| Source, SourceCreate, UploadTicket | Sources |
| Question, Answer, Defer | Questions |
| ChatSession, ChatTurn, Decision | Chat sessions |
| Requirement | Requirement register and detail |
| Document, DocumentVersion, VersionCompare | Documents and viewer |
| SpecPack | Spec Pack |
| Prototype, ShareLink | UX Prototype |
| Artifact, ArtifactVersion | Engineering artifacts |
| Task, TaskSummary, TestCase, TaskGroup | Tasks |
| ChangeRequest, Impact, CrDecision | Change requests |
| TraceRow | Traceability |
| Skill, SkillVersionCreate | Skills |
| LlmProvider, LlmSettings, Usage | LLM providers |
| TaskBundle, AgentStatus, AgentToken | Agent API |
| Job, Problem, PageInfo | Everywhere |

## How each side uses the contract

- **Backend:** routers in `apps/api/app/routers/` implement the operations by `operationId`. CI exports FastAPI’s schema and diffs it against `api/openapi.yaml`; any difference fails the build. Schemathesis runs property-based contract tests against a local stack.
- **Frontend:** `pnpm gen:api` runs `openapi-typescript` to write `packages/api-client/src/schema.d.ts`; `openapi-fetch` gives typed calls. Query hooks in `apps/web/src/api/` wrap them (see artifact 14).
- **Postman:** the collection in artifact 17 has the same 87 requests, generated from this file.
