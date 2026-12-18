# docs: 07b-Best-practices-frontend.md § Performance; 10-CI-pipeline.md; scripts/check-bundle-size.mjs
# paths: apps/web/e2e/perf.spec.ts, apps/web/scripts/check-bundle-size.mjs, .github/workflows/ci.yml
# done: How to try it: run the suite yourself: apps/web/e2e/perf.spec.ts (journeys: npx playwright test apps/web/e2e/perf.spec.ts against the compose stack). It must pass for the phase gate.
@task:P6-PERF-02 @phase:6 @module:performance @feature:meet-performance-targets @area:test @size:M
@depends:P5-TRACE-03,P5-CR-08,P4-TASK-08 @nfr:NFR-07,NFR-11
@skills:playwright-e2e,vitest-rtl-cases
Feature: Check screen load time and bundle size
  As a tech lead
  I want screen load p95 under 2 seconds and the main bundle at most 350 KB gzip, checked in CI
  So that the app stays fast as screens are added

  @positive
  Scenario: All 13 screens load in under 2 seconds at p95 on the seed
    When Playwright loads each screen 20 times on the seeded stack
    Then p95 is under 2 seconds

  @negative
  Scenario: A main bundle over 350 KB gzip fails the build
    Given the main chunk is 361 KB gzip
    When the check runs
    Then the CI job fails and names the chunk

  @affected
  Scenario: Renderer chunks load lazily
    When Engineering artifacts opens
    Then the OpenAPI, ERD and Postman renderer chunks are not in the first load
