# docs: 04-Sample-env.md § Backend variables, § Rules; 05-Codebase-structure.md § Backend: apps/api (settings.py)
# paths: apps/api/app/settings.py, apps/api/tests/unit/test_settings.py, apps/api/.env.example
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_settings.py and read the first scenario: "All groups load from the example env file". Its effect shows in the tasks that build on it.
@task:P1-PLAT-01 @phase:1 @module:platform @feature:platform @area:backend @size:S
@depends:P0-REPO-03 @nfr:NFR-02
@skills:fastapi-endpoint,pytest-cases
Feature: Validate every setting at start-up with pydantic-settings
  As an engineer
  I want one settings class that reads every environment variable and stops the process on a missing value
  So that the app never starts half-configured and secrets never come from code

  @positive
  Scenario: All groups load from the example env file
    Given "apps/api/.env.example" is loaded
    When the settings class is built
    Then "ACCESS_TOKEN_TTL_SECONDS" is 900 and "REFRESH_TOKEN_TTL_SECONDS" is 2592000
    And "UPLOAD_MAX_BYTES" is 104857600

  @negative
  Scenario: A missing required variable names itself
    Given "DATABASE_URL" is not set
    When the settings class is built
    Then start-up stops with an error that names "DATABASE_URL"

  @negative
  Scenario: LLM provider keys are not accepted from the environment
    Given "ANTHROPIC_API_KEY" is set in the environment
    When the settings class is built
    Then the value is ignored and a warning says keys are entered in the app (NFR-02)

  @affected
  Scenario: Production refuses insecure defaults
    Given APP_ENV is "production" and COOKIE_SECURE is "false"
    When the settings class is built
    Then start-up stops with "COOKIE_SECURE must be true in production"
