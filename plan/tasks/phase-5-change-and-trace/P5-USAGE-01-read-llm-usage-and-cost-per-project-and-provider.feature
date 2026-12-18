# docs: 02-PRD.md § LLM providers (item 4); 01-OpenAPI-spec.md § Usage (getUsage); 05-AI-pipeline-product-AI.md § Cost and limits
# paths: apps/api/app/routers/usage.py, apps/api/app/services/usage.py, apps/api/tests/unit/usage/, apps/api/tests/integration/test_usage.py
# done: How to try it: on the compose stack, call getUsage from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Usage groups cost by project and provider". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/usage/.
@task:P5-USAGE-01 @phase:5 @module:usage @feature:track-usage @area:backend @size:M
@depends:P1-LLM-05,P1-AUTH-05 @req:LLM-03
@api:getUsage @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read LLM usage and cost per project and provider
  As a workspace admin
  I want token usage and cost per project and per provider for a month
  So that I can see where the budget goes

  @positive
  Scenario: Usage groups cost by project and provider
    When I GET /v1/usage?month=2026-12
    Then the body lists tokens and cost for "Trackonomy staffing" by provider "anthropic" and "openai"

  @negative
  Scenario: A month in the future is a 422
    When I request month=2027-12
    Then the status is 422

  @negative
  Scenario: Only the workspace admin reads usage
    Given I am an "engineer"
    When I GET /v1/usage
    Then the status is 403

  @affected
  Scenario: Cost uses the price table version of the day
    When two prices apply in one month
    Then each call is costed with the price in force

  @integration
  Scenario: Read on the compose stack
    When I generate once and read usage
    Then the new row shows in the totals
