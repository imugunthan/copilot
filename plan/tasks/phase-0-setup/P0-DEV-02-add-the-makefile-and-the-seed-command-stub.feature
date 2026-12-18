# docs: 11-Docker-setup.md § Common commands; 16-Test-strategy.md § Test data; contract-first-api SKILL § Steps (make postman)
# paths: Makefile, apps/api/app/tools/seed.py, apps/api/app/tools/__init__.py
# done: How to try it: not visible in the app. Run it as described in its paths (Makefile) and check the first scenario: "The seed command runs and reports what it loaded"; the CI job or the compose stack shows the result.
# note: The seed command is a stub here; P2 and later tasks add the Trackonomy staffing sample project to it.
@task:P0-DEV-02 @phase:0 @module:dev-env @feature:platform @area:infra @size:S
@depends:P0-DEV-01
@skills:task-bundle-workflow
Feature: Add the Makefile and the seed command stub
  As an engineer
  I want one-word commands for tests, migrations, the Postman generator and seeding
  So that the commands in the docs work the same on every machine

  @positive
  Scenario: The seed command runs and reports what it loaded
    Given the stack is up
    When I run "docker compose exec api python -m app.tools.seed"
    Then it exits 0 and prints "0 projects seeded (stub)"

  @positive
  Scenario: Make targets map to the documented commands
    When I run "make help"
    Then I see "test-api", "test-web", "migrate", "postman", "seed" and "e2e"

  @negative
  Scenario: The seed command refuses to run in production
    Given APP_ENV is "production"
    When I run the seed command
    Then it exits non-zero with "seeding is disabled in production"

  @affected
  Scenario: Seeding twice is safe
    When I run the seed command twice
    Then the second run reports "nothing to do"
