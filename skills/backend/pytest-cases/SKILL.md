---
name: pytest-cases
description: Use when writing backend tests from a task bundle: positive, negative and affected-flow cases.
---
# Backend test cases

```python
# tests/unit/questions/test_defer.py
pytestmark = pytest.mark.unit

@pytest.mark.flow_positive
async def test_defer_keeps_question_open_in_register(api, product_owner, question):
    r = await api.as_(product_owner).post(f"/v1/questions/{question.id}/defer", json={"reason": "Client to confirm"})
    assert r.status_code == 200
    assert r.json()["status"] == "deferred"

@pytest.mark.flow_negative
@pytest.mark.parametrize("reason", ["", "ab"])
async def test_defer_rejects_short_reason(api, product_owner, question, reason):
    r = await api.as_(product_owner).post(f"/v1/questions/{question.id}/defer", json={"reason": reason})
    assert r.status_code == 422

@pytest.mark.flow_negative
async def test_defer_from_another_workspace_is_404(api, other_workspace_owner, question):
    r = await api.as_(other_workspace_owner).post(f"/v1/questions/{question.id}/defer", json={"reason": "x" * 5})
    assert r.status_code == 404

@pytest.mark.flow_affected
async def test_deferred_question_shows_as_open_item_on_overview(api, product_owner, question):
    await api.as_(product_owner).post(f"/v1/questions/{question.id}/defer", json={"reason": "Client to confirm"})
    overview = (await api.as_(product_owner).get(f"/v1/projects/{question.project_id}/overview")).json()
    assert any(i["ref"] == question.code for i in overview["openItems"])
```

## Rules

- One test file per behaviour; test names say the expected outcome.
- Factories (`tests/factories.py`, factory-boy) build data; no shared mutable fixtures across tests.
- Unit tests: no network, no containers; the DB is a per-test transaction on the testcontainers Postgres.
- Every endpoint has the 401, 403/404 and 422 negatives; every state change has its 409.
- Affected-flow tests assert what another module sees, through that module's API.
- Integration tests (`-m integration`) run against docker compose and cover one full path per feature.
