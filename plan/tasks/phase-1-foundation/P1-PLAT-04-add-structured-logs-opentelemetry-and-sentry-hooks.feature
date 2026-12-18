# docs: 03-TDD.md § Environments, CI/CD and observability; 07a-Best-practices-backend.md § Errors and logging; 09-Third-party-integrations.md (Grafana Cloud + Sentry row)
# paths: apps/api/app/observability/, apps/api/tests/unit/observability/, apps/api/app/main.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/observability/ and read the first scenario: "Logs are JSON with the bound identifiers". Its effect shows in the tasks that build on it.
@task:P1-PLAT-04 @phase:1 @module:platform @feature:platform @area:backend @size:S
@depends:P1-PLAT-03 @nfr:NFR-12
@skills:fastapi-endpoint,pytest-cases
Feature: Add structured logs, OpenTelemetry and Sentry hooks
  As an engineer
  I want JSON logs with workspace, project, job and trace IDs and spans around DB, LLM and job steps
  So that alerts on job failures, provider errors and p95 latency have data to work from

  @positive
  Scenario: Logs are JSON with the bound identifiers
    Given LOG_FORMAT is "json"
    When a request for project "Trackonomy staffing" is handled
    Then the log line has "request_id", "workspace_id", "project_id" and "trace_id"

  @negative
  Scenario: Prompt text, source text and emails never reach the logs
    When an LLM call runs with the source text "Escalate residual demand to recruitment"
    Then no log line contains that text or any email address

  @negative
  Scenario: Telemetry failure never blocks a request
    Given the OTLP endpoint is unreachable
    When a request is handled
    Then the response is returned normally

  @affected
  Scenario: An unhandled error reaches Sentry without the body
    When a route raises an unexpected exception
    Then Sentry receives the event with the release SHA
    And the request body is not attached
