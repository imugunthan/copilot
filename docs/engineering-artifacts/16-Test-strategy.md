# Engineering Co-Pilot · Test strategy

Artifact 16 of 17 · backend and frontend · Dec 18, 2026

Every task ships with unit tests for three flows (positive, negative and affected), and with integration tests that run once its APIs are integrated. CI then adds contract, end-to-end, accessibility and security tests on top. No test calls a real LLM: the fake provider replays recorded responses, so results are repeatable and free.

## Test levels

```mermaid
flowchart TB
  E2E["End-to-end + accessibility<br/>Playwright + axe · 5 journeys"]
  INT["Integration<br/>pytest -m integration on docker compose · Newman · Schemathesis"]
  CON["Contract<br/>code = openapi.yaml · oasdiff · generated client drift"]
  UNIT["Unit and component<br/>pytest (backend) · Vitest + Testing Library (frontend)"]
  E2E --> INT --> CON --> UNIT
```

| Level | Backend | Frontend | Runs | Owner |
| --- | --- | --- | --- | --- |
| Unit | pytest, per service and router; testcontainers Postgres in a per-test transaction | Vitest + Testing Library; MSW from OpenAPI examples | Every push | Task author (agent or engineer) |
| Contract | Export equals `api/openapi.yaml`; oasdiff breaking check; Schemathesis property tests | `check:api-drift` on generated types | Every PR touching the API | Task author |
| Integration | `pytest -m integration` against docker compose; Newman runs the Postman collection | n/a | PRs on `apps/api` or `api/`; nightly | Module owner |
| End-to-end | Real API with the fake LLM provider | Playwright journeys; axe on every screen | PRs on routes; nightly; release | Frontend lead |
| Security | Cross-tenant test for every operation; pip-audit; Trivy | npm audit; CSP and sandbox checks in e2e | Every PR | Tech lead |
| Evaluation (AI quality) | Golden projects through each skill; metrics in the product AI pipeline doc | n/a | Skill or model change; weekly | Tech lead |

## The three unit-test flows

| Flow | What it proves | Backend example | Frontend example |
| --- | --- | --- | --- |
| Positive | The behaviour works for an allowed user with valid input | Defer returns 200 and status `deferred` | Defer dialog closes and the row shows Deferred |
| Negative | Invalid input, missing rights and state conflicts are refused cleanly | 401, 403/404 from another workspace, 422 short reason, 409 already answered | 422 keeps the dialog open with the field error; 409 shows a toast |
| Affected | Related modules see the change | Overview open items include the deferred question | Overview badge count refreshes after deferring |

Rules: test names say the expected outcome; backend tests carry `@pytest.mark.flow_positive|flow_negative|flow_affected`; frontend files group tests in `describe('positive' | 'negative' | 'affected')`. The Co-Pilot counts these markers to show test balance per task.

## Integration tests (after API integration)

- One path per feature through the real API, worker and database: for example, upload a source → indexing job → questions appear → answer → PD generation job → version saved with checks.
- `tests/integration/test_cross_tenant.py` calls every operation in `api/openapi.yaml` with a session from another workspace and expects 404 (or 403 on admin-only routes).
- The Postman collection runs in Newman against the stack; its tests check status codes and save IDs for later requests.
- Schemathesis generates requests from the contract and checks that no response is a 500 and every response matches its schema.

## End-to-end journeys

| Journey | Screens | Key assertions |
| --- | --- | --- |
| Sources to PD | Projects → Sources → chat → Product definition | Questions cite sources; PD generates after the chat; export dialog downloads |
| Spec Pack session | Spec Pack → session drawer → viewer → compare | Generate disabled until the session closes; compare shows added and removed lines |
| Artifacts to tasks | Engineering artifacts → Tasks | Create tasks disabled until 17 of 17; Send ready tasks skips blocked ones |
| Change request | Requirement detail → Change requests | Impact listed before approve; approval creates new versions and flags tasks |
| Admin | LLM providers, Skills | Key shown only as last 4 characters; new skill version becomes active |

The prototype frame test uploads `e2e/fixtures/prototype.html`, whose script tries to read `document.cookie` and call the API; the test asserts both fail.

## Test data

- Factories (`factory-boy`, and TypeScript builders in `src/test/builders.ts`) for every model; no shared fixtures that tests mutate.
- `app.tools.seed` loads the Trackonomy staffing sample project from the prototype for local runs, demos and e2e.
- LLM fixtures in `tests/fixtures/llm/`, keyed by request hash; `pytest --record-llm` records new ones against a sandbox key. Each change to fixtures is reviewed.

## Coverage and quality gates

| Gate | Target |
| --- | --- |
| Changed lines covered (backend and frontend) | ≥ 80% |
| `app/services` overall | ≥ 85% |
| Every non-public operation | Has a cross-tenant test and an authorisation test |
| Every task | At least one positive, one negative and one affected unit test; integration tests per its bundle |
| Accessibility | No serious or critical axe findings |
| Flaky tests | Quarantined within one working day with an issue |

## Non-functional tests

| Test | Tool | When | Target |
| --- | --- | --- | --- |
| Load on read APIs | k6, 200 virtual users | Before each release on staging | p95 < 300 ms |
| Generation time | Timed job runs on golden projects | Weekly | Spec Pack document < 3 min; artifact set < 15 min |
| Failover | Kill the primary LLM provider in staging (fault injection in the gateway) | Before each release | Jobs finish on the fallback provider |
| Restore | Restore an RDS snapshot to a new instance | Quarterly | Under 1 hour |
