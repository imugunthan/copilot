# docs: 05-Codebase-structure.md § Frontend: apps/web; 07b-Best-practices-frontend.md § TypeScript and code style, § Performance; 12-Package-dependency-check.md § Frontend (Node 22, npm)
# paths: apps/web/package.json, apps/web/package-lock.json, apps/web/vite.config.ts, apps/web/vitest.config.ts, apps/web/tsconfig.json, apps/web/eslint.config.js, apps/web/src/main.tsx, apps/web/src/test/setup.ts
# done: How to try it: not visible in the app. Run it as described in its paths (apps/web/package.json) and check the first scenario: "The app builds and renders a placeholder"; the CI job or the compose stack shows the result.
# note: React stays on 18.3.1 and TypeScript on 5.9.3 (Midnight bundle, openapi-typescript); npm is the package manager.
@task:P0-REPO-04 @phase:0 @module:repo @feature:platform @area:infra @size:S
@depends:P0-REPO-01 @nfr:NFR-07
@skills:task-bundle-workflow,vitest-rtl-cases
Feature: Create the empty Vite web app toolchain
  As an engineer
  I want a Vite and React 18 app that builds, lints, type-checks and runs one Vitest test
  So that the frontend workflow can go green before any screen exists

  @positive
  Scenario: The app builds and renders a placeholder
    When I run "npm ci && npm run build"
    Then the build succeeds
    And "dist/index.html" loads one initial script

  @positive
  Scenario: The sanity test runs under Vitest
    When I run "npm test"
    Then one test passes and coverage is written

  @negative
  Scenario: A lint warning fails the build
    Given a component that uses "any"
    When I run "npm run lint"
    Then the command exits non-zero because "--max-warnings 0" is set

  @affected
  Scenario: Lock file drift is caught
    Given "package.json" lists a version that "package-lock.json" does not
    When I run "npm ci"
    Then it refuses the stale lock file
