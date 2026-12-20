# Engineering Co-Pilot · Third-party integrations

Artifact 09 of 17 · backend and frontend · Dec 18, 2026

The product depends on 14 external services. Each is reached through one module in `apps/api/app/integrations/` or `packages/llm/adapters/`, with a fake or local stand-in, so no test and no local run needs a real account.

## Integration list

| Service | Purpose | Side | Module | Auth | Local / test stand-in | Failure behaviour |
| --- | --- | --- | --- | --- | --- | --- |
| Anthropic API | LLM: chat, documents, vision, code | Backend | `packages/llm/adapters/anthropic.py` | Workspace API key (encrypted) | Fake provider | Retry 3× with backoff, then fallback provider |
| OpenAI API | LLM and embeddings | Backend | `adapters/openai.py` | Workspace API key | Fake provider | Same |
| Azure OpenAI | LLM for clients that need Azure | Backend | `adapters/azure_openai.py` | Key + endpoint + deployment | Fake provider | Same |
| Google Gemini (Vertex AI) | LLM | Backend | `adapters/google.py` | Service-account key + project + region | Fake provider | Same |
| Google OIDC | Sign-in | Backend | `security/oidc.py` | OAuth client per env | Magic link locally | Sign-in page shows the error; email sign-in still works |
| Microsoft Entra ID OIDC | Sign-in | Backend | `security/oidc.py` | OAuth client per env (tenant `common`) | Magic link locally | Same |
| Amazon SES | Magic links, invites, budget alerts | Backend | `integrations/ses.py` | IAM task role (SMTP creds) | Mailpit | Retry in the `export` queue; sign-in link resend allowed after 60 s |
| Amazon S3 | Sources, exports, prototypes | Backend | `integrations/s3.py` | IAM task role, prefix per workspace | MinIO | Upload fails visibly; job retries for reads |
| AWS KMS | Encrypts per-workspace data keys | Backend | `security/crypto.py` | IAM task role | `LOCAL_MASTER_KEY` | Requests needing a key fail with 503; no plaintext fallback |
| GitHub (App) | Read-only repository indexing | Backend | `integrations/git_github.py` | GitHub App installation token | Local bare repo fixture | Source marked Failed with the reason |
| GitLab | Read-only repository indexing | Backend | `integrations/git_gitlab.py` | OAuth app, read_repository scope | Local fixture | Same |
| Bitbucket | Read-only repository indexing | Backend | `integrations/git_bitbucket.py` | OAuth consumer, repository:read | Local fixture | Same |
| ClamAV | Virus scan of uploads | Backend | `integrations/clamav.py` | Network-local daemon | compose `clamav` | File rejected while the scanner is down (fail closed) |
| Grafana Cloud + Sentry | Traces, logs, metrics, errors | Both | `observability/`, `src/lib/telemetry.ts` | OTLP token, DSN | Off | Telemetry is best-effort; never blocks a request |

## Contracts with each provider

**LLM providers.** The gateway sends: model, system prompt (skill instructions), messages with source text marked as data, response schema where supported, max tokens. It records provider, model, tokens in, tokens out, cost, latency and outcome in `llm_usage` and on the output version. Zero-retention or no-training options are switched on where the provider account allows it (NFR-03). The keys entered by admins are tested with a cheap call before they are saved.

**Git providers.** Read-only scopes only. The worker clones shallow (`--depth 1`, single branch) into `REPO_CLONE_DIR`, parses with tree-sitter, stores chunks and a module summary, then deletes the clone. Limits: 20,000 files; binary files and anything matching `.gitignore` are skipped; files that look like secrets (`.env`, keys) are never read.

**OIDC.** Authorization Code with PKCE and `state`; only verified emails accepted; the `sub` claim plus provider is the stable identity (`users.auth_provider`, `auth_subject`).

## Frontend-side integrations

| Integration | What the browser does |
| --- | --- |
| Prototype sandbox origin | Loads prototypes in an iframe from `VITE_PROTOTYPE_ORIGIN` only; listens to no messages from it |
| Linked prototypes (Figma, hosted HTML) | Loaded in the same sandboxed iframe; if the site forbids framing, the UI shows Open in new tab |
| Sentry (browser) | Errors with release SHA; no request bodies, no Markdown content |
| OpenTelemetry (browser) | Route-change and fetch spans, linked to API traces with `traceparent` |

## Adding an integration

1. Write a module behind an interface in `app/integrations/` (or an adapter in `packages/llm/adapters/`).
2. Add a local stand-in to docker compose or a fake, and use it in tests.
3. Add its settings to `.env.example`, artifact 04 and the settings class.
4. Add a row to this page with failure behaviour, and a runbook entry for its outage.
