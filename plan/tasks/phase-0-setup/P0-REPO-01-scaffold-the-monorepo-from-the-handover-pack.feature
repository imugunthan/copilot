# docs: 05-Codebase-structure.md § Repository root, § Ownership (CODEOWNERS); 06-Branching-strategy.md § Branches; 00-README.md § Where this goes in the repository
# paths: api/, apps/api/, apps/web/, packages/llm/, skills/, infra/, docs/, db/, .github/, .spectral.yaml, docker-compose.yml, .gitignore, .dockerignore, README.md
# done: Branches main and develop exist with protection rules written down in README.md
# done: How to try it: not visible in the app. Run it as described in its paths (api/) and check the first scenario: "The pack files land where the structure document puts them"; the CI job or the compose stack shows the result.
@task:P0-REPO-01 @phase:0 @module:repo @feature:platform @area:infra @size:M
@skills:task-bundle-workflow
Feature: Scaffold the monorepo from the handover pack
  As a tech lead
  I want the repository laid out exactly as the handover pack describes
  So that every later task lands in a known path and CODEOWNERS can route reviews

  @positive
  Scenario: The pack files land where the structure document puts them
    Given the handover pack folder "engineering-artifacts/repo"
    When the repository is scaffolded
    Then "api/openapi.yaml" has 87 operations and "db/schema.sql" has 32 tables
    And the 14 SKILL.md files sit under "skills/backend", "skills/frontend" and "skills/shared"
    And the 12 Markdown artifacts sit under "docs/engineering-artifacts/"

  @positive
  Scenario: Secrets and build output are ignored
    When I list the ignore rules
    Then ".env" and "node_modules" are ignored by git
    And ".env" is excluded from Docker build contexts by ".dockerignore"
    And only ".env.example" files are tracked

  @negative
  Scenario: No real secret is committed
    Given a file "apps/api/.env" with a line "JWT_SIGNING_KEY=abc"
    When I run "git add -A && git status --short"
    Then "apps/api/.env" is not staged

  @affected
  Scenario: CODEOWNERS routes the sensitive paths to the tech lead
    When I read ".github/CODEOWNERS"
    Then "api/openapi.yaml" lists the tech lead plus one backend and one frontend engineer
    And "apps/api/app/security/", "migrations/" and "packages/llm/" list the tech lead
    And ".github/workflows/**" and "skills/**" list the tech lead
