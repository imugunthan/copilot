from unittest.mock import AsyncMock, MagicMock

import pytest

from app.tools import check_rls

pytestmark = pytest.mark.unit


@pytest.fixture
def audit(monkeypatch: pytest.MonkeyPatch) -> AsyncMock:
    monkeypatch.setenv("DATABASE_URL", "postgresql+asyncpg://localhost/copilot")
    audit = AsyncMock()
    monkeypatch.setattr(check_rls, "find_unprotected_tables", audit)
    return audit


@pytest.mark.flow_positive
def test_check_rls_passes_when_every_tenant_table_has_a_policy(
    audit: AsyncMock, capsys: pytest.CaptureFixture[str]
) -> None:
    audit.return_value = []

    assert check_rls.main() == 0
    assert "All tenant tables" in capsys.readouterr().out
    audit.assert_awaited_once()


@pytest.mark.flow_negative
def test_check_rls_fails_for_a_table_without_a_policy(
    audit: AsyncMock, capsys: pytest.CaptureFixture[str]
) -> None:
    audit.return_value = ["public.widgets"]

    assert check_rls.main() == 1
    assert "public.widgets" in capsys.readouterr().err


@pytest.mark.flow_negative
def test_check_rls_requires_a_database_url(
    monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    monkeypatch.delenv("DATABASE_URL", raising=False)

    assert check_rls.main() == 2
    assert "DATABASE_URL is required" in capsys.readouterr().err


@pytest.mark.flow_affected
async def test_catalog_findings_are_returned_and_engine_is_disposed(monkeypatch: pytest.MonkeyPatch) -> None:
    engine = MagicMock()
    connection = AsyncMock()
    engine.connect.return_value.__aenter__.return_value = connection
    engine.dispose = AsyncMock()
    connection.execute.return_value = MagicMock()
    connection.execute.return_value.scalars.return_value = iter(["public.widgets"])
    monkeypatch.setattr(check_rls, "create_async_engine", lambda _url: engine)

    assert await check_rls.find_unprotected_tables("postgresql+asyncpg://localhost/copilot") == [
        "public.widgets"
    ]
    connection.execute.assert_awaited_once()
    engine.dispose.assert_awaited_once()
