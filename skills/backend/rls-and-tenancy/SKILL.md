---
name: rls-and-tenancy
description: Use when touching data access, sessions, workers or anything that could cross workspaces.
---
# Row-level security and tenancy

- The API middleware decodes the token, then runs `SET LOCAL app.workspace_id = '<uuid>'` at the start of each transaction. Workers do the same in `job_context`.
- The app connects as `copilot_app`, which does not own the tables; `FORCE ROW LEVEL SECURITY` covers owners anyway.
- Never filter by `workspace_id` in application code as the only protection; RLS is the guard, filters are for indexes.
- Never accept `workspaceId` from a request body or path for authorisation.
- S3 keys start with `ws/<workspace_id>/`; the worker IAM role is limited to that prefix through session tags.
- Cache keys in Redis start with `ws:<workspace_id>:`.
- Tests: `tests/integration/test_cross_tenant.py` calls every operation in `api/openapi.yaml` with a session from another workspace and expects 404 (or 403 for admin-only routes). Add your new operation's fixture to it.
