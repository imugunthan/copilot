# Engineering Co-Pilot · Best practice guide · backend

Artifact 07 of 17 (part A) · FastAPI, SQLAlchemy, Celery, LLM gateway · Dec 18, 2026

These are the rules reviewers check in every backend PR. Ruff, mypy, the contract check, the RLS check and the tests enforce most of them; the rest are review items.

## Design

1. **Contract first.** Change `api/openapi.yaml`, then the code. The CI contract job fails if they differ.
2. **Thin routers, rich services.** Routers parse, authorise and call one service function. Business rules live in `app/services/`.
3. **One transaction per request.** The `Db` dependency opens it and sets `app.workspace_id`; services never commit themselves.
4. **Long work is a job.** Over 2 seconds → Celery job with progress; the API returns `202` with the `Job`.
5. **Append-only history.** Documents, artifacts, skills and tasks get new version rows. Never update approved content.
6. **Idempotency.** POSTs that start jobs accept `Idempotency-Key`; jobs dedupe on (project, kind, input hash).

## Security and tenancy

- Row-level security is the tenant guard. Never trust a workspace ID from the request.
- Return 404, not 403, for an ID from another workspace, so existence never leaks.
- Secrets: provider keys and Git tokens through `security/crypto.py` only (envelope encryption); never log them, never return them.
- Uploads: check type by content (libmagic), size ≤ 100 MB, ClamAV scan before parsing.
- Prompts: source text marked as data; instructions inside sources are ignored by the skill; `scrub.py` removes secret patterns.
- Every approval, generation, export, key change, member change and agent hand-off writes an `audit_events` row.

## Data access

- SQLAlchemy 2 async style: `select()`, `session.scalars()`. No lazy loading in async code (`lazy="raise"` on relationships); load what you need with `selectinload`.
- No N+1: list endpoints are covered by a query-count test (`assert_max_queries(3)`).
- Pagination by cursor (`id` is uuidv7, so it sorts by time); never `OFFSET` on large tables.
- Statement timeout 15 s for API sessions; long reads move to a job.
- Enums are Postgres enums mirrored as Python `StrEnum`.

## Errors and logging

- Raise `AppError`; the handler returns RFC 9457 problem JSON with a stable `type` URL per error kind.
- Validation errors list every field in `errors[]`.
- `structlog` JSON logs with `request_id`, `workspace_id`, `project_id`, `job_id`, `trace_id`. Never log request bodies, prompts, source text or emails.
- OpenTelemetry spans around DB calls, LLM calls (with provider, model and token counts as attributes) and job steps.

## LLM work

- Only through `packages/llm`. Ruff bans provider SDK imports elsewhere.
- Every output records skill version, model and inputs; checks run before an output is saved as Generated.
- Structured outputs use Pydantic models as the response schema; parse failures retry once with the error.
- Tests use the fake provider; new fixtures are recorded deliberately and reviewed like code.

## Code style

- Python 3.12, type hints everywhere, `mypy --strict` clean.
- Ruff rules: E, F, I, B, UP, S (security), ASYNC, RUF, PL, SIM, TID; line length 110; `ruff format`.
- Names: modules and functions `snake_case`; Pydantic models end in `In`, `Out` or `Create`; services are verbs (`defer`, `approve_version`).
- No module-level side effects except router and task registration.

## Testing

- Every endpoint: positive, the 401, 403 or 404, 422 and 409 negatives, and the affected-flow checks its task lists.
- Coverage ≥ 80% on changed files (diff-cover in CI); 85% overall target for `app/services`.
- Integration tests cover each feature end to end on docker compose; the cross-tenant test covers every operation.
- Migration tests: upgrade, downgrade, upgrade in CI.

## Performance targets

| Measure | Target |
| --- | --- |
| API p95 for reads | < 300 ms |
| API p95 for writes (non-job) | < 500 ms |
| Screen data load (p95) | < 2 s (NFR-07) |
| Spec Pack document generation | < 3 min (NFR-08) |
| Full artifact set | < 15 min (NFR-08) |
| Retrieval (hybrid search + rerank) | < 300 ms before rerank |
