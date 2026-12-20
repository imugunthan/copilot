"""Generate the Postman collection from the published OpenAPI contract."""

import argparse
import json
import re
import sys
from http import HTTPStatus
from pathlib import Path
from typing import Any
from uuid import UUID, uuid5

import yaml

ROOT = Path(__file__).resolve().parents[2]
COLLECTION_ID = UUID("e6e6e07b-e131-5a1e-8e17-4ba10707c294")
METHODS = {"delete", "get", "head", "options", "patch", "post", "put", "trace"}
BODY_VARIABLES = {
    "switchWorkspace": {"workspaceId": "workspaceId"},
    "createProject": {"productOwnerId": "userId", "techLeadId": "userId"},
    "addSource": {"uploadId": "uploadId"},
    "createChangeRequest": {"targetVersionId": "versionId"},
    "putProviderKey": {"apiKey": "providerKey"},
}
SESSION_OPERATIONS = {"oidcCallback", "verifyMagicLink", "refreshSession", "getMe"}
CAPTURE_FIELDS = {
    "createProject": ("projectId", "id"),
    "createUpload": ("uploadId", "uploadId"),
    "addSource": ("sourceId", "source?.id"),
    "createSession": ("sessionId", "id"),
    "generateDocument": ("jobId", "id"),
    "createChangeRequest": ("crId", "id"),
    "createSkill": ("skillId", "id"),
}


def resolve(ref_or_object: dict, contract: dict) -> dict:
    reference = ref_or_object.get("$ref")
    if not reference:
        return ref_or_object
    if not reference.startswith("#/"):
        raise ValueError(f"Unsupported OpenAPI reference: {reference}")
    resolved = contract
    for part in reference[2:].split("/"):
        resolved = resolved[part.replace("~1", "/").replace("~0", "~")]
    return resolved


def capture_script(operation_id: str) -> list[str]:
    if operation_id in SESSION_OPERATIONS:
        return [
            "const s = pm.response.json(); pm.environment.set('csrfToken', s.csrfToken); "
            "pm.environment.set('userId', s.user.id); "
            "if (s.memberships?.length) pm.environment.set('workspaceId', s.memberships[0].workspaceId);"
        ]
    if operation_id in CAPTURE_FIELDS:
        name, field = CAPTURE_FIELDS[operation_id]
        return [f"const b = pm.response.json(); pm.environment.set('{name}', b.{field});"]
    if operation_id == "createAgentToken":
        return ["pm.environment.set('agentToken', pm.response.json().token);"]
    return []


def required_fields(schema: dict, contract: dict) -> list[str]:
    resolved = resolve(schema, contract)
    fields = list(resolved.get("required", []))
    for part in resolved.get("allOf", []):
        fields.extend(part.get("required", []))
    return list(dict.fromkeys(fields))


def response_tests(operation: dict, contract: dict) -> list[str]:
    responses = operation["responses"]
    status = next(
        (
            code
            for code in responses
            if code.isdecimal() and HTTPStatus.OK <= int(code) < HTTPStatus.BAD_REQUEST
        ),
        None,
    )
    if status is None:
        raise ValueError(f"{operation['operationId']} requires a concrete success or redirect response")
    tests = [f"pm.test('status is {status}', () => pm.response.to.have.status({status}));"]
    response = resolve(responses[status], contract)
    media = response.get("content", {}).get("application/json")
    if media is not None:
        tests.append("pm.test('JSON body', () => pm.response.to.be.json);")
        schema = media.get("schema", {})
        required = required_fields(schema, contract)
        if required and "$ref" in schema:
            name = schema["$ref"].rsplit("/", 1)[1]
            keys = ", ".join(map(repr, required))
            tests.append(
                f"pm.test({f'{name} has required fields'!r}, "
                f"() => pm.expect(pm.response.json()).to.include.all.keys({keys}));"
            )
    return tests + capture_script(operation["operationId"])


def make_request(path: str, method: str, operation: dict, path_parameters: list, contract: dict) -> dict:
    operation_id = operation["operationId"]
    route = re.sub(r"\{([^{}]+)\}", r"{{\1}}", path)
    url: dict[str, Any] = {
        "raw": "{{baseUrl}}" + route,
        "host": ["{{baseUrl}}"],
        "path": route.strip("/").split("/"),
    }
    parameters = {}
    for definition in path_parameters + operation.get("parameters", []):
        parameter = resolve(definition, contract)
        if parameter["in"] == "query":
            name = parameter["name"]
            required = parameter.get("required", False)
            parameters[name] = {
                "key": name,
                "value": "{{" + name + "}}" if required else "",
                "disabled": not required,
            }
    if parameters:
        url["query"] = list(parameters.values())

    security = operation.get("security", contract.get("security", []))
    cookie_session = any("cookieAuth" in requirement for requirement in security)
    bearer = any("agentToken" in requirement for requirement in security)
    streams = any(
        "text/event-stream" in resolve(response, contract).get("content", {})
        for response in operation["responses"].values()
    )
    headers = [{"key": "Accept", "value": "text/event-stream" if streams else "application/json"}]
    if cookie_session and method in {"post", "put", "patch", "delete"}:
        headers.append({"key": "X-CSRF-Token", "value": "{{csrfToken}}"})

    summary = operation.get("summary", operation_id)
    description = operation.get("description", summary)
    if description.rstrip(".") == summary:
        description = summary
    elif description.startswith("Allowed:"):
        description = f"{summary} {description}"
    request = {"method": method.upper(), "header": headers, "url": url, "description": description}
    if bearer:
        request["auth"] = {
            "type": "bearer",
            "bearer": [{"key": "token", "value": "{{agentToken}}", "type": "string"}],
        }
    request_body = resolve(operation.get("requestBody", {}), contract)
    media = request_body.get("content", {}).get("application/json")
    if media is not None:
        headers.append({"key": "Content-Type", "value": "application/json"})
        example = media.get("example", {})
        substitutions = BODY_VARIABLES.get(operation_id, {})
        if substitutions:
            example = {**example, **{field: "{{" + name + "}}" for field, name in substitutions.items()}}
        request["body"] = {
            "mode": "raw",
            "raw": json.dumps(example, indent=2),
            "options": {"raw": {"language": "json"}},
        }
    return request


def request_ids(previous: str) -> dict[tuple[str, str], str]:
    """Preserve request IDs so existing Postman links survive regeneration."""
    return {
        (item["request"]["method"], item["request"]["url"]["raw"]): item["id"]
        for folder in json.loads(previous)["item"]
        for item in folder["item"]
        if "id" in item
    }


def generate(contract: dict, ids: dict[tuple[str, str], str]) -> str:
    folders: dict[str, list] = {tag["name"]: [] for tag in contract.get("tags", [])}
    existing_order = {request_id: index for index, request_id in enumerate(ids.values())}
    for path, item in contract["paths"].items():
        for method, operation in item.items():
            if method not in METHODS:
                continue
            request = make_request(path, method, operation, item.get("parameters", []), contract)
            key = (request["method"], request["url"]["raw"])
            request_id = ids.get(key) or str(uuid5(COLLECTION_ID, operation["operationId"]))
            tag = (operation.get("tags") or ["Other"])[0]
            folders.setdefault(tag, []).append(
                {
                    "id": request_id,
                    "name": operation.get("summary", operation["operationId"]),
                    "request": request,
                    "event": [
                        {
                            "listen": "test",
                            "script": {
                                "type": "text/javascript",
                                "exec": response_tests(operation, contract),
                            },
                        }
                    ],
                }
            )

    info = contract["info"]
    version = info["version"].split(".", 1)[0]
    collection = {
        "info": {
            "_postman_id": str(COLLECTION_ID),
            "name": f"{info['title']} v{version}",
            "description": (
                "Generated from api/openapi.yaml. Sign in first (Auth → Email a sign-in link, "
                "open Mailpit at http://localhost:8025, then Auth → Sign in with an emailed link "
                "with the token). That request stores csrfToken, userId and workspaceId. "
                "Create a project next; later requests reuse the IDs saved in the environment."
            ),
            "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json",
        },
        "item": [
            {
                "name": tag,
                "item": sorted(
                    requests, key=lambda item: existing_order.get(item["id"], len(existing_order))
                ),
            }
            for tag, requests in folders.items()
            if requests
        ],
    }
    return json.dumps(collection, indent=2)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--contract", type=Path, default=ROOT / "api/openapi.yaml")
    parser.add_argument("--output", type=Path, default=ROOT / "api/postman/copilot.postman_collection.json")
    parser.add_argument("--check", action="store_true", help="fail if the committed collection differs")
    args = parser.parse_args()

    previous = args.output.read_text(encoding="utf-8") if args.output.exists() else None
    contract = yaml.safe_load(args.contract.read_text(encoding="utf-8"))
    generated = generate(contract, request_ids(previous) if previous else {})
    if args.check:
        if generated != previous:
            print("Postman collection is stale. Run make postman and commit the result.", file=sys.stderr)
            return 1
    else:
        args.output.write_text(generated, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
