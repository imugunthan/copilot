---
name: fastapi-endpoint
description: Use when adding or changing a FastAPI route in apps/api/app/routers.
---
# FastAPI endpoint

## Shape of a router

```python
# apps/api/app/routers/questions.py
from fastapi import APIRouter, Depends, status
from app.deps import CurrentUser, Db, require_project_role
from app.schemas.questions import Defer, QuestionOut
from app.services import questions as svc

router = APIRouter(tags=["Questions"])

@router.post(
    "/questions/{question_id}/defer",
    operation_id="deferQuestion",
    response_model=QuestionOut,
    responses={404: {"model": Problem}, 409: {"model": Problem}, 422: {"model": Problem}},
)
async def defer_question(question_id: UUID, body: Defer, db: Db, user: CurrentUser) -> QuestionOut:
    question = await svc.get_for_update(db, question_id)          # 404 if not in this workspace (RLS)
    await require_project_role(db, user, question.project_id, {"product_owner", "tech_lead"})
    return QuestionOut.model_validate(await svc.defer(db, question, body.reason, actor=user))
```

## Rules

- `operation_id` equals the `operationId` in `api/openapi.yaml`. The route path, status codes and response model match the contract.
- Routers stay thin: parse, authorise, call one service function, return. Business rules live in `app/services/`, never in routers or models.
- Authorisation through dependencies (`CurrentUser`, `require_project_role`, `require_workspace_admin`). Never read `workspace_id` from the request; the session sets it on the connection for RLS.
- Errors: raise `AppError(status, type, title, detail)`; the handler renders RFC 9457 problem JSON. Never return a 500 on purpose.
- Writes from the browser need the CSRF dependency (applied on the router group, not per route).
- Anything over 2 seconds becomes a Celery job (see `celery-job`); the route returns `202` with the `Job`.
- Log with `structlog` bound fields (`project_id`, `job_id`), never request bodies or source text.

## Tests to write

- Positive: correct status and body for an allowed role.
- Negative: 401 without a session, 403 for a reviewer, 404 for an ID from another workspace, 422 for each invalid field, 409 for the state conflict.
- Affected flow: what other modules see afterwards (for example, Overview open-item count, trace gaps).
