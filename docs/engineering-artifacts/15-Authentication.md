# Engineering Co-Pilot · Authentication and authorisation

Artifact 15 of 17 · backend and frontend · Dec 18, 2026

People sign in with Google or Microsoft (OIDC) or an emailed magic link. The API then sets two httpOnly cookies: a 15-minute access token and a 30-day refresh token that rotates on every use. Coding agents never use cookies: they use project-scoped bearer tokens on `/agent/*` only. Authorisation is role-based per workspace and per project, and row-level security in Postgres backs every check.

## Sign-in with OIDC

```mermaid
sequenceDiagram
  autonumber
  participant B as Browser (web app)
  participant A as API
  participant I as Google / Microsoft
  B->>A: GET /v1/auth/oidc/google/start
  A-->>B: 302 to IdP (state, nonce, PKCE challenge in a short-lived signed cookie)
  B->>I: User signs in and consents
  I-->>B: 302 /auth/callback?code&state
  B->>A: POST /v1/auth/oidc/callback {idp, code, state}
  A->>I: Exchange code + PKCE verifier for ID token
  A->>A: Verify signature, nonce and email_verified, then find or create the user by provider and sub
  A-->>B: 200 Session {user, memberships, csrfToken} + Set-Cookie copilot_at, copilot_rt
  B->>B: Route to /w/<slug>/projects (or the saved redirect)
```

## Magic link

1. `POST /auth/magic-link {email}` always answers 202, whether or not the email exists (no account discovery). It is rate-limited to 60 per minute per IP and 5 per hour per email.
2. The email holds a single-use token (32 random bytes; only its SHA-256 is stored), valid for 15 minutes.
3. `POST /auth/magic-link/verify {token}` signs the user in exactly like the OIDC callback.

## Tokens and cookies

| Item | Value |
| --- | --- |
| Access token | JWT, RS256 (HS256 only locally), 15 minutes. Claims: `sub` (user ID), `ws` (current workspace ID), `sid` (session ID), `iat`, `exp`, `iss`. |
| Refresh token | Opaque random token, 30 days, stored hashed in Redis by session ID; rotated on every refresh. Reuse of an old refresh token revokes the whole session (theft detection). |
| Cookies | `copilot_at` and `copilot_rt`: `HttpOnly; Secure; SameSite=Lax; Path=/`. `copilot_rt` is scoped to `/v1/auth`. |
| CSRF | Double submit: the session response returns `csrfToken`; the web app sends it as `X-CSRF-Token` on every non-GET; the API compares it with the value bound to the session. |
| Workspace switch | `POST /auth/switch-workspace {workspaceId}` issues a new access token whose `ws` is that workspace, after a membership check. |
| Sign-out | `POST /auth/logout` revokes the refresh token and clears both cookies. |

## Agent tokens

| Item | Value |
| --- | --- |
| Created by | Tech lead, per project (`POST /projects/{id}/agent-tokens`); shown once |
| Format | `cpa_` + 40 random characters; stored as SHA-256 |
| Scopes | `agent:read` (pull bundles), `agent:status` (report status) |
| Lifetime | Up to 90 days; revocable at once |
| Accepted on | `/v1/agent/*` only; any other route returns 401 |
| Tenancy | The token's project sets `workspace_id` for RLS |

## Authorisation

| Role | Scope | Can do |
| --- | --- | --- |
| Workspace admin | Workspace | Members, LLM providers and settings, skills, usage, audit; everything a product owner can in any project |
| Workspace member | Workspace | See projects they belong to |
| Product owner | Project | Sources, answers, PD approval, prototype, change requests on product scope |
| Tech lead | Project | Spec Pack sessions and approval, artifacts, tasks, agent tokens, technical change requests |
| Engineer | Project | Read everything, send tasks, mark tasks done after review |
| Reviewer | Project | Read and comment; approve only when named on a document |

Backend: one dependency per rule (`require_workspace_admin`, `require_project_role({...})`); routes declare them, and a test checks that every non-public route in `api/openapi.yaml` has one. IDs from another workspace return 404 because RLS hides the row.

Frontend: route guards in `beforeLoad` (artifact 13) stop unauthorised screens; buttons for actions the role cannot take are hidden, or disabled with the reason. The UI is a convenience, the API is the authority.

## Frontend session handling

```ts
// src/api/client.ts (sketch)
export const api = createClient<paths>({ baseUrl: env.VITE_API_BASE_URL, credentials: 'include' });
api.use({
  onRequest({ request }) {
    if (request.method !== 'GET') request.headers.set('X-CSRF-Token', getCsrfToken());
    return request;
  },
  async onResponse({ request, response }) {
    if (response.status !== 401 || request.url.includes('/auth/')) return response;
    const refreshed = await refreshOnce();               // single in-flight refresh shared by all requests
    if (!refreshed) { redirectToSignIn(); return response; }
    return fetch(request.clone());                       // retry the original request once
  },
});
```

- The CSRF token lives in memory (from the session query), never in localStorage.
- Server-sent event streams use the same cookies (`withCredentials: true`); an expired token closes the stream, and the hook refreshes and reconnects.

## Tests

| Flow | Positive | Negative | Affected |
| --- | --- | --- | --- |
| OIDC | Valid code creates the session and cookies | Bad state, replayed code, unverified email → 400/401 | First sign-in of an invited email joins the inviting workspace |
| Magic link | Valid token signs in | Expired, reused or unknown token → 401; rate limit → 429 | Same response for unknown emails |
| Refresh | Rotates and issues a new access token | Reused old refresh token revokes the session | All tabs keep working after one refresh |
| CSRF | Write with the header succeeds | Write without it → 403 | GET routes unaffected |
| Agent token | Pulls a bundle, reports status | Expired, revoked, wrong project or non-agent route → 401/403/404 | Reported status unblocks dependent tasks |
