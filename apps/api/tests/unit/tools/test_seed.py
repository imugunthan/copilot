import pytest

from app.tools.seed import main

pytestmark = pytest.mark.unit


@pytest.mark.flow_positive
def test_seed_stub_has_no_work(monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]) -> None:
    monkeypatch.setenv("APP_ENV", "local")

    assert main() == 0
    assert "0 projects seeded (stub)" in capsys.readouterr().out
    assert main() == 0
    assert "nothing to do" in capsys.readouterr().out


@pytest.mark.flow_negative
def test_seed_refuses_production(monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]) -> None:
    monkeypatch.setenv("APP_ENV", "production")

    assert main() == 1
    assert "seeding is disabled in production" in capsys.readouterr().err
