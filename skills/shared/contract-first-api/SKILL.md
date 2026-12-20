---
name: contract-first-api
description: Use before changing any API: update api/openapi.yaml first, then the backend router, then regenerate the frontend client.
---
# Contract-first API changes

The contract in `api/openapi.yaml` is the source of truth. Backend and frontend both follow it, and CI fails when either drifts.

## Steps

1. Edit `api/openapi.yaml`: add or change the operation, its schemas and error responses. Reuse `components.responses.E4xx` and `Problem`.
2. Run `npx @stoplight/spectral-cli lint api/openapi.yaml --ruleset .spectral.yaml` and fix every warning.
3. Check you are not breaking `/v1`: `npx oasdiff breaking origin/main:api/openapi.yaml api/openapi.yaml`. A breaking change needs a new operation or `/v2`, never an edit in place.
4. Backend: implement the router with the same `operationId` as the function name (see `fastapi-endpoint`).
5. Frontend: `npm run gen:api` in `apps/web`, then use the new types through the query hooks (see `tanstack-query-hooks`).
6. Postman: regenerate `api/postman/` with `make postman`.

## Rules

- Additive changes only in `/v1`: new optional fields, new operations, new enum values at the end.
- Every operation lists its error statuses; 401 on every non-public operation; 404 (never 403) for an ID in another workspace.
- Long work returns `202` with a `Job`. Never block a request for more than 2 seconds.
- Field names are camelCase in JSON, snake_case in Python and SQL; Pydantic aliases do the mapping.

## Done when

- [ ] Spectral clean, no breaking diff
- [ ] Contract test in CI passes (code export equals the YAML)
- [ ] `src/api/schema.d.ts` regenerated in the same PR
