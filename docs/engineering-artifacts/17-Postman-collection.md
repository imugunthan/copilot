# Engineering Co-Pilot · Postman collection

Artifact 17 of 17 · backend contract, used by frontend and QA · Dec 18, 2026

The collection has **87 requests in 19 folders**, one for every operation in `api/openapi.yaml`. It is generated from the contract, so it never drifts. Files: [`copilot.postman_collection.json`](repo/api/postman/copilot.postman_collection.json) (Postman v2.1) and three environments, [`local`](repo/api/postman/local.postman_environment.json), [`dev`](repo/api/postman/dev.postman_environment.json) and [`staging`](repo/api/postman/staging.postman_environment.json). There is no production environment on purpose.

## Folders

| Folder | Requests | Folder | Requests |
| --- | --- | --- | --- |
| Auth | 8 | Spec Pack | 3 |
| Workspaces | 6 | UX Prototype | 3 |
| Projects | 7 | Engineering artifacts | 5 |
| Sources | 5 | Tasks | 5 |
| Questions | 3 | Change requests | 5 |
| Chat sessions | 7 | Traceability | 1 |
| Requirements | 2 | Skills | 5 |
| Documents | 7 | LLM providers | 7 |
| Jobs | 2 | Agent | 5 |
| Audit | 1 | **Total** | **87** |

## What every request carries

- `{{baseUrl}}` and path variables such as `{{projectId}}`, filled from the environment.
- `X-CSRF-Token: {{csrfToken}}` on every write that uses the browser session.
- `Authorization: Bearer {{agentToken}}` on the Agent folder's agent routes.
- A JSON body example taken from the contract where the operation has one.
- Tests: the expected status code on every request; for the 62 requests that return a named resource, a JSON check and a check that its required fields are present; 12 requests save IDs or tokens into the environment for the next steps.

## Running it

**In Postman (local stack):**

1. `docker compose up`, then import the collection and the `local` environment.
2. Auth → *Email a sign-in link* (any email), open Mailpit at `http://localhost:8025`, copy the token from the link.
3. Auth → *Sign in with an emailed link* with that token. It saves `csrfToken`, `userId` and `workspaceId`; Postman keeps the cookies.
4. Projects → *Create a project* saves `projectId`. Sources → *Get a presigned upload URL*, then *Register an uploaded file* saves `uploadId` and `sourceId`.
5. Continue folder by folder; requests that need an ID you have not created yet show an empty variable.

**In CI (Newman):** the backend integration job runs `newman run api/postman/copilot.postman_collection.json -e api/postman/local.postman_environment.json` against docker compose. A seed step signs in a test user and writes `csrfToken` into the environment before the run.

## Variables

| Variable | Set by | Used for |
| --- | --- | --- |
| `baseUrl` | Environment file | Every request |
| `csrfToken`, `userId`, `workspaceId` | Sign-in, OIDC callback, refresh, Me | Writes, workspace routes |
| `projectId`, `uploadId`, `sourceId`, `sessionId`, `crId`, `skillId`, `jobId` | The create requests | Later requests |
| `agentToken` | Agent → *Create an agent token* | Agent routes |
| `questionId`, `decisionId`, `documentId`, `versionId`, `baseVersionId`, `revisionId`, `artifactId`, `taskId`, `tokenId` | Copy from a list response | Detail and action requests |
| `provider`, `providerKey`, `idp`, `taskCode`, `code` | Environment defaults (`anthropic`, `google`, `TASK-211`, `PD-REQ-014`) or typed in | Admin, auth and agent routes |

`csrfToken`, `agentToken` and `providerKey` are marked secret in the environments.

## Keeping it in sync

- Regenerate after every contract change from `api/openapi.yaml` (add the generator script to `tools/` in phase 1), and commit the result in the same PR as the contract change.
- CI fails if the committed collection differs from the regenerated one.
- Frontend developers use the collection to try endpoints before the UI exists; QA uses it for exploratory tests on dev and staging.
