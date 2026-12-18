# docs: 01-OpenAPI-spec.md § Conventions (Idempotency, Rate limits); 04-Sample-env.md (Rate limits row); 15-Authentication.md § Magic link
# paths: apps/api/app/ratelimit.py, apps/api/app/idempotency.py, apps/api/tests/unit/test_ratelimit.py, apps/api/tests/unit/test_idempotency.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/test_ratelimit.py and read the first scenario: "A repeated key within 24 hours returns the first result". Its effect shows in the tasks that build on it.
@task:P1-PLAT-05 @phase:1 @module:platform @feature:platform @area:backend @size:M
@depends:P1-PLAT-03 @nfr:NFR-04
@skills:fastapi-endpoint,celery-job,pytest-cases
Feature: Rate-limit by user and IP and honour Idempotency-Key
  As an engineer
  I want Redis rate limits (600 per minute per user, 60 per minute per IP for magic links) and an Idempotency-Key middleware
  So that abuse is throttled and a repeated POST that starts a job returns the first result

  @positive
  Scenario: A repeated key within 24 hours returns the first result
    Given a POST that started job "generate_document" with Idempotency-Key "7f9e2c4a-gen-tdd-r4"
    When the same request is sent again with the same key
    Then the response is the first job, not a second job

  @negative
  Scenario: The 601st request in a minute returns 429 with Retry-After
    Given a user has sent 600 requests in the last minute
    When the user sends one more
    Then the status is 429 and "Retry-After" is set

  @negative
  Scenario: The magic-link limit is per IP and per email
    Given one IP sent 60 magic-link requests in a minute
    When it sends a 61st
    Then the status is 429
    And a sixth request for the same email within an hour is also 429

  @affected
  Scenario: Rate-limit keys are workspace-prefixed in Redis
    When a limit counter is written
    Then its key starts with "ws:" followed by the workspace id
