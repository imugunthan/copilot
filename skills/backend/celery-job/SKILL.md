---
name: celery-job
description: Use when work takes more than 2 seconds: indexing, generation, export, impact analysis.
---
# Celery job

```python
# apps/api/app/worker/tasks/generate.py
@celery_app.task(bind=True, queue="generate", acks_late=True, max_retries=3, autoretry_for=(TransientError,),
                 retry_backoff=True, retry_jitter=True)
def generate_document(self, job_id: str) -> None:
    with job_context(job_id) as job:                  # sets app.workspace_id, loads the job row, marks running
        job.progress(5, "Building context")
        ctx = build_context(job.document_id)
        for i, section in enumerate(ctx.sections, 1):
            job.progress(5 + 90 * i // len(ctx.sections), f"Section {i} of {len(ctx.sections)}")
            write_section(ctx, section)
        result = run_checks(ctx)                     # failed checks → one retry with the failures, then Failed
        job.succeed(result_ref=f"document_version:{result.version_id}")
```

## Rules

- One queue per job kind: `ingest`, `generate`, `artifacts`, `impact`, `export`.
- Idempotent: the job row is unique on (project, kind, input hash) while queued or running; re-running a finished step is a no-op.
- Progress goes through `job.progress()`; it writes the row and publishes to Redis for the SSE stream.
- Never mark an output Ready until every check passed. Partial output stays as Failed with the check results.
- Retry only transient errors (provider 5xx, timeouts, rate limits). Validation failures do not retry.
- Every task sets the workspace on its DB session before any query (RLS applies to workers too).

## Tests

- Unit: the step functions with the fake LLM provider; the failure path saves Failed with checks.
- Integration: enqueue through the API, follow `/jobs/{id}/stream` to `done`.
