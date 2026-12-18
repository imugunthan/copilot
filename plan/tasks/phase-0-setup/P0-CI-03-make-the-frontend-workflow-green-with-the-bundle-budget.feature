# docs: 10-CI-pipeline.md § Frontend workflow, § Targets; 07b-Best-practices-frontend.md § Performance; 16-Test-strategy.md § Coverage and quality gates
# paths: .github/workflows/frontend.yml, apps/web/scripts/check-bundle-size.mjs, apps/web/playwright.config.ts, apps/web/e2e/smoke.spec.ts
# done: How to try it: not visible in the app. Run it as described in its paths (.github/workflows/frontend.yml) and check the first scenario: "The initial bundle is measured against 350 KB gzip"; the CI job or the compose stack shows the result.
@task:P0-CI-03 @phase:0 @module:ci @feature:platform @area:infra @size:M
@depends:P0-REPO-04,P0-CI-02 @nfr:NFR-07
@skills:task-bundle-workflow,vitest-rtl-cases,playwright-e2e
Feature: Make the frontend workflow green with the bundle budget
  As a tech lead
  I want the frontend workflow to run checks, unit, build, security and e2e jobs with the 350 KB budget
  So that no frontend change can merge with type errors, stale API types or a bloated bundle

  @positive
  Scenario: The initial bundle is measured against 350 KB gzip
    Given a production build
    When "node scripts/check-bundle-size.mjs dist 358400" runs
    Then it prints the gzip size of the initial JavaScript
    And exits 0 while the size is under 358400 bytes

  @negative
  Scenario: An oversized initial bundle fails the build job
    Given the entry chunk grows to 400 KB gzip
    When the "build" job runs the budget script
    Then the job fails with "lazy-load the route"

  @negative
  Scenario: A secret-looking VITE variable fails CI
    Given "apps/web/.env.example" defines "VITE_API_SECRET"
    When the checks job runs
    Then the job fails because a "VITE_*" name contains "SECRET"

  @affected
  Scenario: Stale generated types fail the drift check
    Given "api/openapi.yaml" changed and "src/api/schema.d.ts" did not
    When "npm run check:api-drift" runs
    Then the command exits non-zero
