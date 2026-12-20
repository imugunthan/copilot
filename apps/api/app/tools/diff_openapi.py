"""Compare FastAPI's exported operations with the published contract."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any

import yaml  # type: ignore[import-untyped]

type Document = dict[str, Any]
type Route = tuple[str, str]

METHODS = {"delete", "get", "head", "options", "patch", "post", "put", "trace"}
ANNOTATIONS = {"description", "summary", "title", "example", "examples", "externalDocs"}
NAMED_MAPS = {
    "properties",
    "patternProperties",
    "$defs",
    "dependentSchemas",
    "content",
    "headers",
    "encoding",
}
UNORDERED_LISTS = {"required", "enum", "security", "type"}


def normalize(value: Any, document: Document, refs: tuple[str, ...] = (), *, named_map: bool = False) -> Any:
    if isinstance(value, list):
        return [normalize(item, document, refs) for item in value]
    if not isinstance(value, dict):
        return value

    reference = value.get("$ref")
    if not named_map and isinstance(reference, str) and reference.startswith("#/"):
        if reference in refs:
            return {"recursiveRef": len(refs) - refs.index(reference)}
        target = document
        for part in reference[2:].split("/"):
            target = target[part.replace("~1", "/").replace("~0", "~")]
        siblings = {key: item for key, item in value.items() if key != "$ref"}
        return normalize(target | siblings if siblings else target, document, (*refs, reference))

    result = {}
    for key, item in value.items():
        if not named_map and key in ANNOTATIONS:
            continue
        normalized = normalize(item, document, refs, named_map=not named_map and key in NAMED_MAPS)
        if not named_map and key in UNORDERED_LISTS and isinstance(normalized, list):
            normalized = sorted(normalized, key=lambda entry: json.dumps(entry, sort_keys=True))
        result[key] = normalized
    return result


def operations(document: Document, *, exported: bool = False) -> dict[Route, Document]:
    result = {}
    for path, item in document["paths"].items():
        route_path = path.removeprefix("/v1") if exported and path.startswith("/v1/") else path
        for method, operation in item.items():
            if method in METHODS:
                parameters = {}
                for parameter in item.get("parameters", []) + operation.get("parameters", []):
                    normalized = normalize(parameter, document)
                    parameters[(normalized["in"], normalized["name"])] = normalized

                result[(route_path, method)] = {
                    "operationId": operation.get("operationId"),
                    "parameters": [parameters[key] for key in sorted(parameters)],
                    "requestBody": normalize(operation.get("requestBody"), document),
                    "responses": normalize(operation["responses"], document),
                    "security": normalize(
                        {"security": operation.get("security", document.get("security", []))}, document
                    )["security"],
                }
    return result


def diff_contracts(
    contract: Document, generated: Document, *, allow_unimplemented: bool = False
) -> list[str]:
    expected_operations = operations(contract)
    actual_operations = operations(generated, exported=True)
    differences = []
    for route in sorted(expected_operations.keys() | actual_operations.keys()):
        path, method = route
        expected = expected_operations.get(route)
        actual = actual_operations.get(route)
        operation_id = (expected or actual or {}).get("operationId") or "<missing operationId>"
        label = f"{operation_id} ({method.upper()} {path})"

        if expected is None:
            differences.append(f"{label}: missing from contract")
        elif actual is None:
            if not allow_unimplemented:
                differences.append(f"{label}: missing from export")
        else:
            differences.extend(operation_differences(label, expected, actual))
    return differences


def operation_differences(label: str, expected: Document, actual: Document) -> list[str]:
    differences = []
    if expected["operationId"] != actual["operationId"]:
        differences.append(f"{label}: operationId differs (got {actual['operationId']})")

    expected_statuses = expected["responses"].keys()
    actual_statuses = actual["responses"].keys()
    if expected_statuses != actual_statuses:
        expected_codes = ", ".join(sorted(map(str, expected_statuses)))
        actual_codes = ", ".join(sorted(map(str, actual_statuses)))
        differences.append(
            f"{label}: response statuses differ (expected {expected_codes}, got {actual_codes})"
        )
    elif expected["responses"] != actual["responses"]:
        differences.append(f"{label}: responses differ")

    for field, message in (
        ("parameters", "parameters differ"),
        ("requestBody", "request body differs"),
        ("security", "security differs"),
    ):
        if expected[field] != actual[field]:
            differences.append(f"{label}: {message}")
    return differences


def read_document(path: Path) -> Document:
    document = yaml.safe_load(path.read_text(encoding="utf-8"))
    if not isinstance(document, dict) or not isinstance(document.get("paths"), dict):
        raise ValueError(f"{path} must contain an OpenAPI paths object")
    return document


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("contract", type=Path)
    parser.add_argument("generated", type=Path)
    parser.add_argument(
        "--allow-unimplemented", action="store_true", help="allow routes absent from the export"
    )
    args = parser.parse_args(argv)

    try:
        differences = diff_contracts(
            read_document(args.contract),
            read_document(args.generated),
            allow_unimplemented=args.allow_unimplemented,
        )
    except (OSError, ValueError, KeyError, TypeError, yaml.YAMLError) as error:
        print(f"Cannot compare OpenAPI documents: {error}", file=sys.stderr)
        return 2

    if differences:
        print("\n".join(differences), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
