---
name: sqlalchemy-model-and-migration
description: Use when adding a table or column: SQLAlchemy 2 model, Alembic migration and row-level security together.
---
# Model and migration

## Model

```python
# apps/api/app/models/question.py
class Question(TenantBase):            # TenantBase adds id (uuidv7), workspace_id, created_at
    __tablename__ = "questions"
    project_id: Mapped[UUID] = mapped_column(ForeignKey("projects.id", ondelete="CASCADE"))
    code: Mapped[str]
    text: Mapped[str]
    status: Mapped[QuestionStatus] = mapped_column(default=QuestionStatus.open)
    defer_reason: Mapped[str | None]
    __table_args__ = (
        UniqueConstraint("project_id", "code"),
        CheckConstraint("status <> 'deferred' OR defer_reason IS NOT NULL"),
    )
```

## Migration

```bash
alembic revision --autogenerate -m "questions: add defer_reason"
```

Then edit the generated file by hand:

- Add the RLS statements for a new table: `ENABLE` and `FORCE ROW LEVEL SECURITY`, and the `<table>_tenant` policy on `workspace_id` (copy from `migrations/templates/rls.py`).
- Write `downgrade()`; CI runs upgrade → downgrade → upgrade.
- Large tables: add indexes `CONCURRENTLY` in a separate revision with `op.get_context().autocommit_block()`.
- Never edit a migration that is already on `develop`.

## Rules

- Columns follow `docs/03-Tables-and-fields.md`; a new column updates that page in the same PR.
- Versioned content (`*_versions`, `audit_events`) is insert-only; never write an UPDATE for it.
- Enums are Postgres enums; add new values at the end with `ALTER TYPE … ADD VALUE`.
- `python -m app.tools.check_rls` must pass: every table with `workspace_id` has a policy.
