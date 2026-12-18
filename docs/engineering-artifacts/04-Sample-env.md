# Engineering Co-Pilot · Sample env

Artifact 04 of 17 · backend and frontend · Dec 18, 2026

The backend and the frontend have separate environment files: [`repo/apps/api/.env.example`](repo/apps/api/.env.example) and [`repo/apps/web/.env.example`](repo/apps/web/.env.example). Copy each to `.env` for local work; the values in them run as-is with `docker compose up`. Outside local, values come from AWS Secrets Manager and SSM Parameter Store, injected into ECS tasks. Nothing secret is ever committed or baked into an image.

## Environments

| Environment | Web | API | Sandbox origin | Data | LLM provider |
| --- | --- | --- | --- | --- | --- |
| local | `http://localhost:5173` | `http://localhost:8000/v1` | `http://localhost:8081` | docker compose, seeded | Fake (recorded fixtures) |
| dev | `https://dev.copilot.reckonsys.com` | `https://api.dev.copilot.reckonsys.com/v1` | `https://proto.dev.copilot.reckonsys.com` | Seeded sample projects | Workspace keys (sandbox accounts) |
| staging | `https://staging.copilot.reckonsys.com` | `https://api.staging.copilot.reckonsys.com/v1` | `https://proto.staging.copilot.reckonsys.com` | Anonymised copy, refreshed weekly | Workspace keys |
| production | `https://copilot.reckonsys.com` | `https://api.copilot.reckonsys.com/v1` | `https://proto.copilot.reckonsys.com` | Customer data | Workspace keys |

The sandbox origin is a different registrable domain in production (for example `copilot-proto.com`) if the security review asks for it; see ADR-010.

## Backend variables (API and workers)

| Group | Variables | Local value | Elsewhere |
| --- | --- | --- | --- |
| Runtime | `APP_ENV`, `LOG_LEVEL`, `LOG_FORMAT`, `API_BASE_URL`, `WEB_BASE_URL`, `CORS_ALLOWED_ORIGINS` | local, INFO, console | per env; `LOG_FORMAT=json` |
| Database | `DATABASE_URL`, `DATABASE_POOL_SIZE`, `DATABASE_MAX_OVERFLOW`, `DATABASE_STATEMENT_TIMEOUT_MS`, `DATABASE_APP_ROLE` | compose Postgres | RDS; secret from Secrets Manager |
| Redis and Celery | `REDIS_URL`, `CELERY_BROKER_URL`, `CELERY_RESULT_BACKEND`, `CELERY_QUEUES`, `CELERY_WORKER_CONCURRENCY` | compose Redis | ElastiCache; one worker service per queue group |
| Storage | `S3_ENDPOINT_URL`, `S3_REGION`, `S3_BUCKET_SOURCES`, `S3_BUCKET_EXPORTS`, `S3_BUCKET_PROTOTYPES`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `UPLOAD_MAX_BYTES`, `PRESIGNED_URL_TTL_SECONDS` | MinIO | S3 with IAM task roles; no access keys |
| Encryption | `KMS_KEY_ID`, `LOCAL_MASTER_KEY` | local key | KMS alias per env; `LOCAL_MASTER_KEY` unset |
| Auth | `JWT_SIGNING_KEY` / `JWT_PRIVATE_KEY_PATH`, `JWT_ISSUER`, `ACCESS_TOKEN_TTL_SECONDS`, `REFRESH_TOKEN_TTL_SECONDS`, `COOKIE_DOMAIN`, `COOKIE_SECURE`, `OIDC_*`, `MAGIC_LINK_TTL_SECONDS` | HS256 dev key, insecure cookies | RS256 key from Secrets Manager; secure cookies |
| Email | `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `EMAIL_FROM` | Mailpit | Amazon SES SMTP |
| LLM gateway | `LLM_FAKE_PROVIDER`, `LLM_REQUEST_TIMEOUT_SECONDS`, `LLM_MAX_RETRIES`, `LLM_CONTEXT_BUDGET_RATIO`, `EMBEDDING_DIMENSIONS` | fake on | fake off; keys come from the app, not env |
| Ingestion | `CLAMAV_HOST`, `CLAMAV_PORT`, `PANDOC_PATH`, `REPO_CLONE_DIR`, `REPO_MAX_FILES` | compose ClamAV | ClamAV sidecar |
| Prototype | `PROTOTYPE_ORIGIN`, `SHARE_LINK_SIGNING_KEY` | `localhost:8081` | sandbox domain; key from Secrets Manager |
| Git providers | `GITHUB_APP_ID`, `GITHUB_APP_PRIVATE_KEY_PATH`, `GITLAB_OAUTH_*`, `BITBUCKET_OAUTH_*` | empty (repo linking off) | one app or OAuth client per env |
| Observability | `OTEL_SERVICE_NAME`, `OTEL_EXPORTER_OTLP_ENDPOINT`, `OTEL_EXPORTER_OTLP_HEADERS`, `SENTRY_DSN` | off | Grafana Cloud, Sentry |
| Rate limits | `RATE_LIMIT_PER_USER_PER_MINUTE`, `RATE_LIMIT_MAGIC_LINK_PER_IP_PER_MINUTE` | 600, 60 | same |

The settings class (`app/settings.py`, pydantic-settings) validates every variable at start-up. A missing required value stops the process with the variable's name; the app never starts half-configured.

## Frontend variables (web app)

| Variable | Purpose | Local | Production |
| --- | --- | --- | --- |
| `VITE_APP_ENV` | Shows an environment badge outside production | local | production |
| `VITE_API_BASE_URL` | API base | `http://localhost:8000/v1` | `https://api.copilot.reckonsys.com/v1` |
| `VITE_PROTOTYPE_ORIGIN` | Only origin the prototype frame may load | `http://localhost:8081` | `https://proto.copilot.reckonsys.com` |
| `VITE_AUTH_PROVIDERS` | Sign-in buttons | google,microsoft,email | same |
| `VITE_SENTRY_DSN` | Browser error reporting | empty | set |
| `VITE_OTEL_COLLECTOR_URL` | Browser traces | empty | set |
| `VITE_FEATURE_FLAGS` | Flags for unfinished features | empty | empty |
| `VITE_DEFAULT_THEME` | First-visit theme | dark | dark |
| `VITE_BUILD_SHA` | Shown in the user menu | local | commit SHA from CI |

Frontend variables are build-time and public: Vite inlines `VITE_*` into the bundle. A secret in this file is a leak, so CI fails if any `VITE_*` name contains `KEY`, `SECRET` or `TOKEN`.

## Rules

- `.env` is in `.gitignore`; only `.env.example` is committed. A new variable is added to the example, this page and the settings class in the same PR.
- LLM provider keys are never environment variables. Workspace admins enter them in the app, and they are stored encrypted per workspace (NFR-02).
- Local uses `LLM_FAKE_PROVIDER=true`, so no one needs a provider key to run the stack or the tests.
