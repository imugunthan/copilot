# Engineering Co-Pilot · Docker setup for development

Artifact 11 of 17 · backend and frontend · Dec 18, 2026

`docker compose up` starts the whole product locally: 12 services, with no cloud accounts and no LLM keys. The backend and frontend each have their own multi-stage Dockerfile; compose uses their `dev` targets with source mounted for hot reload. The files are [`repo/docker-compose.yml`](repo/docker-compose.yml), [`repo/apps/api/Dockerfile`](repo/apps/api/Dockerfile), [`repo/apps/web/Dockerfile`](repo/apps/web/Dockerfile) and [`repo/apps/web/nginx.conf`](repo/apps/web/nginx.conf). The compose file passes the official Compose schema and `docker compose config`; both Dockerfiles pass hadolint.

## Services

| Service | Image / build | Port | Purpose |
| --- | --- | --- | --- |
| postgres | `pgvector/pgvector:pg16` | 5432 | Database with pgvector |
| redis | `redis:7-alpine` | 6379 | Celery broker, rate limits, SSE fan-out |
| minio | `minio/minio` | 9000, console 9001 | S3 stand-in |
| minio-init | `minio/mc` | n/a | Creates the three buckets once |
| mailpit | `axllent/mailpit` | 8025 (UI), 1025 (SMTP) | Catches magic-link and invite emails |
| clamav | `clamav/clamav:stable` | 3310 | Upload virus scan |
| migrate | backend `dev` target | n/a | `alembic upgrade head`, then exits |
| api | backend `dev` target | 8000 | FastAPI with reload |
| worker | backend `dev` target | n/a | Celery worker on all five queues |
| beat | backend `dev` target | n/a | Scheduled jobs (stale-link check, usage roll-up) |
| web | frontend `dev` target | 5173 | Vite dev server |
| prototype-sandbox | `nginx:1.27-alpine` | 8081 | Serves uploaded prototypes from a separate origin |
| playwright (profile `e2e`) | `mcr.microsoft.com/playwright:v1.66.1-noble` | n/a | Runs end-to-end tests against `web` |

## Start-up order

```mermaid
flowchart LR
  PG[postgres healthy] --> MG[migrate completes]
  RD[redis healthy] --> MG
  MI[minio] --> MG
  MG --> API[api]
  MG --> WK[worker]
  MG --> BT[beat]
  API --> WEB[web]
```

## Common commands

| Task | Command |
| --- | --- |
| First run | `cp apps/api/.env.example apps/api/.env && cp apps/web/.env.example apps/web/.env && docker compose up` |
| Backend only | `docker compose up api worker` |
| Seed sample projects | `docker compose exec api python -m app.tools.seed` |
| New migration | `docker compose exec api alembic revision --autogenerate -m "<what>"` |
| Backend tests | `docker compose exec api pytest -m unit` · `pytest -m integration` |
| Frontend tests | `docker compose exec web npm test` |
| End-to-end | `docker compose --profile e2e up --exit-code-from playwright` |
| Read emails | open `http://localhost:8025` |
| Reset everything | `docker compose down -v` |

## Images

**Backend (`apps/api/Dockerfile`).** Python 3.12 slim (Debian bookworm) with pandoc, git and libmagic. The `deps` stage installs `requirements.lock` with uv. The `dev` target runs uvicorn with reload. The `runtime` target copies only the app, packages and migrations, runs as user 10001 (non-root), has a `/healthz` health check, and serves the API by default. Workers use the same image with a Celery command, so API and workers always run the same code.

**Frontend (`apps/web/Dockerfile`).** Node 22 slim; `npm ci` from the lockfile. `dev` runs Vite; `build` produces `dist/` with build-time `VITE_*` arguments; `runtime` is nginx 1.27 serving the SPA with long cache on hashed assets, `no-cache` on `index.html`, and security headers including the Content Security Policy. Production serves `dist/` from S3 and CloudFront instead; this image is for previews and e2e.

## Production mapping

| Local | AWS |
| --- | --- |
| postgres | RDS PostgreSQL 16 with pgvector, Multi-AZ in production |
| redis | ElastiCache Redis 7 |
| minio | S3 (sources, exports, prototypes buckets; prototypes behind its own CloudFront and domain) |
| mailpit | Amazon SES |
| clamav | ClamAV sidecar in the worker task |
| api, worker, beat | ECS Fargate services from the backend runtime image |
| web | S3 + CloudFront |
| prototype-sandbox | CloudFront distribution on the sandbox domain |

## Rules

- Pin base images by tag in Dockerfiles; Renovate opens PRs for digest updates weekly.
- Never bake secrets or `.env` files into images (`.dockerignore` excludes them).
- Containers run as non-root; the runtime filesystem is read-only except `/tmp`.
