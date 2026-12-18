# docs: 11-Docker-setup.md § Services, § Start-up order, § Common commands; 04-Sample-env.md § Backend variables, § Rules; 11-Docker-setup.md § Rules
# paths: docker-compose.yml, apps/api/.env.example, apps/web/.env.example, apps/api/Dockerfile, apps/web/Dockerfile, apps/web/nginx.conf, infra/local/prototype-sandbox.conf
# done: README lists the first-run command and the Mailpit URL http://localhost:8025
# done: How to try it: not visible in the app. Run it as described in its paths (docker-compose.yml) and check the first scenario: "Every service reaches its healthy state in order"; the CI job or the compose stack shows the result.
# note: schema.sql needs the pg_uuidv7 extension; the pgvector/pgvector:pg16 image does not ship it. See Open point OP-04 in BUILD_PLAN.md.
@task:P0-DEV-01 @phase:0 @module:dev-env @feature:platform @area:infra @size:M
@depends:P0-REPO-03,P0-REPO-04 @nfr:NFR-12
@skills:task-bundle-workflow
Feature: Bring the docker compose stack up healthy
  As an engineer
  I want "docker compose up" to start the full local stack from the example env files
  So that anyone can run the product with no cloud account and no LLM key

  @positive
  Scenario: Every service reaches its healthy state in order
    Given I copied both ".env.example" files to ".env"
    When I run "docker compose up -d --wait"
    Then postgres, redis and minio are healthy before "migrate" completes
    And "api", "worker", "beat", "web" and "prototype-sandbox" are running
    And MinIO has the buckets "copilot-local-sources", "copilot-local-exports" and "copilot-local-prototypes"

  @positive
  Scenario: The fake LLM provider is on by default
    When I read the running "api" environment
    Then "LLM_FAKE_PROVIDER" is "true"
    And no provider key variable is set

  @negative
  Scenario: A missing required variable stops the process by name
    Given the "DATABASE_URL" variable is removed from "apps/api/.env"
    When the "api" container starts
    Then it exits with a message that names "DATABASE_URL"

  @affected
  Scenario: Reset leaves no data behind
    Given the stack ran and wrote rows
    When I run "docker compose down -v" and start the stack again
    Then the database is empty and the migration runs from base
