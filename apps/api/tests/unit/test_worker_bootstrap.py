import pytest

from app.worker.celery_app import app

pytestmark = pytest.mark.unit


@pytest.mark.flow_positive
def test_worker_uses_the_configured_local_broker(monkeypatch: pytest.MonkeyPatch) -> None:
    broker = "redis://redis:6379/1"
    monkeypatch.setenv("CELERY_BROKER_URL", broker)

    assert app.main == "copilot"
    assert app.conf.broker_url == broker
