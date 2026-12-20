# Engineering Co-Pilot

This monorepo contains the API contract and Postman collection in `api/`, the FastAPI and React scaffolds in `apps/`, the reference schema in `db/`, and the shared gateway location in `packages/llm/`. See the [build plan](plan/BUILD_PLAN.md) and [engineering handover](docs/engineering-artifacts/00-README.md).

## Run locally with Docker Compose

For the first run, copy the example environment files and start the stack.

```sh
cp apps/api/.env.example apps/api/.env
cp apps/web/.env.example apps/web/.env
docker compose up -d --wait
```

Open the [web app](http://localhost:5173) and [Mailpit](http://localhost:8025). The API health check is at [localhost:8000/healthz](http://localhost:8000/healthz). The API uses the fake LLM provider by default. When running the backend directly on the host, use `localhost` instead of `postgres` in `DATABASE_URL`.

If host ports 5432 or 9000 are occupied, set `COPILOT_POSTGRES_PORT` or `COPILOT_MINIO_PORT` in a root `.env` before starting Compose. The containers still use the standard ports on their internal network.

Use `docker compose down` to stop the stack and keep its data. `docker compose down -v` also deletes the local database and object storage volumes.

## Check the scaffold

Run `python3 -m unittest discover -s infra/tests` to verify the handover layout, environment file exclusions, and ownership rules. The Phase 0 app, Compose, migration, and CI tasks are tracked in [task status](plan/TASK_STATUS.md).

## Branches and review

Start each task on `task/<TASK-ID>-<slug>` from `develop` and open one pull request per task. Use `develop` for integration and `main` for releases.

Apply GitHub branch protection to both `main` and `develop`. Require pull requests, the `Backend required checks` and `Frontend required checks` jobs, linear history through squash merges, and at least one approving review. Require two reviews for changes to paths owned by the tech lead, including approval from a code owner. Block direct pushes. Confirm the team handles and write access in [.github/CODEOWNERS](.github/CODEOWNERS) before enabling code-owner review. Both summary jobs report on every pull request. The underlying jobs run when relevant files change, including shared Compose inputs. Pushes to `develop` and `main` run both full workflows. See the [branching strategy](docs/engineering-artifacts/06-Branching-strategy.md).
