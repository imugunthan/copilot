# docs: 10-CI-pipeline.md § Backend workflow (Contract job), § Files the team creates with the first tasks; 01-OpenAPI-spec.md § Conventions (Versioning); contract-first-api SKILL § Steps, § Rules
# paths: apps/api/app/tools/export_openapi.py, apps/api/app/tools/diff_openapi.py, apps/api/tests/unit/tools/test_diff_openapi.py, .spectral.yaml, .github/workflows/backend.yml
# done: How to try it: not visible in the app. Run it as described in its paths (apps/api/app/tools/export_openapi.py) and check the first scenario: "Identical contracts produce no diff"; the CI job or the compose stack shows the result.
# note: The empty app exports no operations yet, so the diff job is allowed to treat missing operations as "not yet implemented" until P1 routers land. Decide the switch-over point in this task.
@task:P0-CI-02 @phase:0 @module:ci @feature:platform @area:infra @size:M
@depends:P0-CI-01
@skills:contract-first-api,fastapi-endpoint
Feature: Add the contract tooling: export, diff, Spectral and oasdiff
  As a tech lead
  I want CI to export FastAPI's schema, diff it against api/openapi.yaml and fail on breaking changes
  So that the contract stays the source of truth for backend and frontend

  @positive
  Scenario: Identical contracts produce no diff
    Given the exported schema equals "api/openapi.yaml" for the implemented operations
    When I run "python -m app.tools.diff_openapi api/openapi.yaml /tmp/generated.yaml"
    Then it exits 0

  @negative
  Scenario: A changed response status fails the diff
    Given the generated schema returns 200 where the contract says 201 for "createProject"
    When the diff runs
    Then it exits non-zero and names "createProject"

  @negative
  Scenario: A breaking change against main fails oasdiff
    Given a pull request removes the optional field "client" from the Project schema
    When "oasdiff breaking" runs against main
    Then the contract job fails

  @affected
  Scenario: Spectral warnings block the merge
    Given a new operation has no "operationId"
    When Spectral runs with "--fail-severity warn"
    Then the contract job fails and the frontend workflow also runs because "api/openapi.yaml" changed
