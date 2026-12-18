# docs: 05-Codebase-structure.md § Backend: apps/api; 07a-Best-practices-backend.md § Code style; 12-Package-dependency-check.md § Backend (Python 3.12)
# paths: apps/api/app/main.py, apps/api/app/__init__.py, apps/api/tests/unit/test_health.py, apps/api/pyproject.toml, apps/api/requirements.lock, apps/api/Dockerfile
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_health.py and read the first scenario: "The API answers the health check". Its effect shows in the tasks that build on it.
@task:P0-REPO-03 @phase:0 @module:repo @feature:platform @area:backend @size:S
@depends:P0-REPO-01 @nfr:NFR-12
@skills:task-bundle-workflow,fastapi-endpoint,pytest-cases
Feature: Create the empty FastAPI app with a health check and sanity test
  As an engineer
  I want a FastAPI app that starts, answers /healthz and passes ruff, mypy and pytest
  So that CI can go green on an empty backend before any feature exists

  @positive
  Scenario: The API answers the health check
    Given the API container is started from the "runtime" target
    When I request GET /healthz
    Then the response status is 200
    And the body reports "ok"

  @negative
  Scenario: An unknown path returns 404
    When I request GET /nope
    Then the response status is 404

  @negative
  Scenario: A dependency outside the lock file is refused
    Given "pyproject.toml" adds a package that is missing from "requirements.lock"
    When the lock freshness check runs
    Then the check fails and names the package

  @affected
  Scenario: Lint and type rules apply from the first commit
    When I run "ruff check ." and "mypy app packages"
    Then both pass with strict typing
    And importing the "anthropic" package in "app/" fails ruff with the gateway-only message
