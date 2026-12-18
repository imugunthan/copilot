# docs: 01-OpenAPI-spec.md § Conventions (Errors), § Error responses; 07a-Best-practices-backend.md § Errors and logging; 05-Codebase-structure.md § Backend (errors.py, main.py)
# paths: apps/api/app/errors.py, apps/api/app/main.py, apps/api/tests/unit/test_errors.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_errors.py and read the first scenario: "An AppError renders as problem JSON". Its effect shows in the tasks that build on it.
@task:P1-PLAT-03 @phase:1 @module:platform @feature:platform @area:backend @size:S
@depends:P1-PLAT-01 @nfr:NFR-07
@skills:fastapi-endpoint,pytest-cases
Feature: Return RFC 9457 problem JSON with request IDs and CORS
  As an engineer
  I want one error handler, one request ID per call and an explicit CORS allow-list
  So that the web app and the agents get the same typed error shape and every log line can be traced

  @positive
  Scenario: An AppError renders as problem JSON
    When a route raises AppError(409, "conflict", "Question already answered")
    Then the response content type is "application/problem+json"
    And the body has "type", "title", "status" and "detail"

  @negative
  Scenario: Validation errors list every field
    When I POST /v1/projects with an empty name and no client
    Then the status is 422
    And "errors[]" lists "name" and "client"

  @negative
  Scenario: An unlisted origin gets no CORS headers
    Given CORS_ALLOWED_ORIGINS is "http://localhost:5173"
    When a request comes from "https://evil.example"
    Then no "Access-Control-Allow-Origin" header is returned

  @affected
  Scenario: Every response carries the request id used in logs
    When any request completes
    Then the response has an "X-Request-ID" header
    And the same id appears in the structured log line for that request
