from copy import deepcopy
from pathlib import Path

import pytest
import yaml

from app.tools.diff_openapi import diff_contracts, main
from app.tools.export_openapi import main as export_main

pytestmark = pytest.mark.unit


@pytest.fixture
def contract() -> dict:
    return {
        "paths": {
            "/projects": {
                "post": {
                    "operationId": "createProject",
                    "responses": {
                        "201": {
                            "description": "Created",
                            "content": {
                                "application/json": {"schema": {"$ref": "#/components/schemas/Project"}}
                            },
                        },
                    },
                },
            },
        },
        "components": {
            "schemas": {"Project": {"type": "object", "properties": {"description": {"type": "string"}}}}
        },
    }


@pytest.mark.flow_positive
def test_identical_contracts_produce_no_diff(contract: dict) -> None:
    assert diff_contracts(contract, deepcopy(contract)) == []


@pytest.mark.flow_negative
def test_changed_response_status_names_the_operation(contract: dict) -> None:
    generated = deepcopy(contract)
    responses = generated["paths"]["/projects"]["post"]["responses"]
    responses["200"] = responses.pop("201")

    assert diff_contracts(contract, generated) == [
        "createProject (POST /projects): response statuses differ (expected 201, got 200)"
    ]


@pytest.mark.flow_negative
def test_changed_referenced_property_type_is_detected(contract: dict) -> None:
    generated = deepcopy(contract)
    generated["components"]["schemas"]["Project"]["properties"]["description"]["type"] = "integer"

    assert diff_contracts(contract, generated) == ["createProject (POST /projects): responses differ"]


@pytest.mark.flow_affected
def test_implementations_can_use_v1_prefix_and_different_documentation(contract: dict) -> None:
    generated = deepcopy(contract)
    generated["paths"]["/v1/projects"] = generated["paths"].pop("/projects")
    generated["paths"]["/v1/projects"]["post"]["responses"]["201"]["description"] = "Project created"

    assert diff_contracts(contract, generated) == []


@pytest.mark.flow_affected
def test_rollout_option_allows_only_unimplemented_operations(contract: dict) -> None:
    generated = {"paths": {}}

    assert diff_contracts(contract, generated, allow_unimplemented=True) == []
    assert diff_contracts(contract, generated) == ["createProject (POST /projects): missing from export"]
    assert diff_contracts(generated, contract, allow_unimplemented=True) == [
        "createProject (POST /projects): missing from contract"
    ]
    changed = deepcopy(contract)
    changed["paths"]["/projects"]["post"]["operationId"] = "addProject"
    assert diff_contracts(contract, changed, allow_unimplemented=True) == [
        "createProject (POST /projects): operationId differs (got addProject)"
    ]


@pytest.mark.flow_positive
def test_command_reads_a_contract_and_export(
    contract: dict, tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    path = tmp_path / "contract.yaml"
    path.write_text(yaml.safe_dump(contract), encoding="utf-8")

    assert main([str(path), str(path)]) == 0
    assert capsys.readouterr().out == ""
    assert main([str(path), str(tmp_path / "missing.yaml")]) == 2
    assert "missing.yaml" in capsys.readouterr().err


@pytest.mark.flow_affected
def test_export_omits_health_endpoint(capsys: pytest.CaptureFixture[str]) -> None:
    export_main()

    exported = yaml.safe_load(capsys.readouterr().out)
    assert exported["openapi"].startswith("3.1.")
    assert "/healthz" not in exported["paths"]


@pytest.mark.flow_negative
def test_cli_reports_response_drift(
    contract: dict, tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    expected = tmp_path / "contract.yaml"
    generated = tmp_path / "generated.yaml"
    expected.write_text(yaml.safe_dump(contract), encoding="utf-8")
    responses = contract["paths"]["/projects"]["post"]["responses"]
    responses["200"] = responses.pop("201")
    generated.write_text(yaml.safe_dump(contract), encoding="utf-8")

    assert main([str(expected), str(generated)]) == 1
    assert "createProject" in capsys.readouterr().err


@pytest.mark.flow_affected
def test_path_parameter_order_does_not_mask_schema_drift(contract: dict) -> None:
    contract["paths"]["/projects"]["parameters"] = [
        {"name": "limit", "in": "query", "schema": {"type": "integer"}},
        {"name": "cursor", "in": "query", "schema": {"type": "string"}},
    ]
    generated = deepcopy(contract)
    parameters = generated["paths"]["/projects"].pop("parameters")
    generated["paths"]["/projects"]["post"]["parameters"] = list(reversed(parameters))

    assert diff_contracts(contract, generated) == []
    parameters[0]["schema"]["type"] = "string"
    assert diff_contracts(contract, generated) == ["createProject (POST /projects): parameters differ"]
