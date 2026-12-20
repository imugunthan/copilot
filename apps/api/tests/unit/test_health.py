import tomllib
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from packaging.requirements import Requirement
from packaging.utils import canonicalize_name

from app.main import app

pytestmark = pytest.mark.unit
API_ROOT = Path(__file__).resolve().parents[2]


@pytest.mark.flow_positive
def test_api_answers_the_health_check() -> None:
    with TestClient(app) as client:
        response = client.get("/healthz")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
    assert "/healthz" not in app.openapi()["paths"]


@pytest.mark.flow_negative
def test_unknown_path_returns_404() -> None:
    with TestClient(app) as client:
        response = client.get("/nope")

    assert response.status_code == 404


def assert_dependencies_locked(project_dependencies: list[str]) -> None:
    locked = {}
    for line in (API_ROOT / "requirements.lock").read_text().splitlines():
        if line and not line.startswith(("#", " ")):
            requirement = Requirement(line)
            locked[canonicalize_name(requirement.name)] = requirement.specifier

    for declaration in project_dependencies:
        dependency = Requirement(declaration)
        assert locked.get(canonicalize_name(dependency.name)) == dependency.specifier, (
            f"{dependency.name} is missing from requirements.lock or its pin differs"
        )


@pytest.mark.flow_affected
def test_declared_dependencies_match_the_lock() -> None:
    config = tomllib.loads((API_ROOT / "pyproject.toml").read_text())
    assert_dependencies_locked(config["project"]["dependencies"] + config["dependency-groups"]["dev"])


@pytest.mark.flow_negative
def test_dependency_outside_the_lock_file_is_refused() -> None:
    with pytest.raises(AssertionError, match=r"unlocked-example is missing from requirements\.lock"):
        assert_dependencies_locked(["unlocked-example==1.0"])


@pytest.mark.flow_affected
def test_strict_types_and_gateway_only_import_rules_apply() -> None:
    config = tomllib.loads((API_ROOT / "pyproject.toml").read_text())["tool"]

    assert config["mypy"]["strict"] is True
    lint = config["ruff"]["lint"]
    assert "TID" in lint["select"]
    banned = lint["flake8-tidy-imports"]["banned-api"]
    assert banned["anthropic"]["msg"] == (
        "Call LLMs through packages/llm (the gateway), never the SDK directly."
    )
