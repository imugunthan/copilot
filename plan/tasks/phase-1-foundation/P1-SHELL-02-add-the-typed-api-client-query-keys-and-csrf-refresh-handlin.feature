# docs: 15-Authentication.md § Frontend session handling; 14-State-management.md § Query keys, § Cache settings; 07b-Best-practices-frontend.md § Structure
# paths: apps/web/src/api/client.ts, apps/web/src/api/keys.ts, apps/web/src/api/schema.d.ts, apps/web/src/api/client.test.ts, apps/web/src/test/handlers.ts
# done: How to try it: open the web app on the compose stack, then do the first scenario by hand: "A write carries the CSRF token from memory". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test.
@task:P1-SHELL-02 @phase:1 @module:web-shell @feature:platform @area:frontend @size:M
@depends:P1-SHELL-01,P1-AUTH-01 @nfr:NFR-04
@skills:tanstack-query-hooks,contract-first-api,vitest-rtl-cases
Feature: Add the typed API client, query keys and CSRF refresh handling
  As an engineer
  I want an openapi-fetch client that adds X-CSRF-Token, refreshes once on 401 and a central query-key file
  So that every screen calls the API the same safe way with types generated from the contract

  @positive
  Scenario: A write carries the CSRF token from memory
    Given the session query returned a csrfToken
    When the client sends a POST
    Then the request has the "X-CSRF-Token" header and GETs do not

  @positive
  Scenario: One refresh is shared by concurrent 401s
    Given three requests answer 401 at once
    When the client refreshes
    Then exactly one POST /auth/refresh is sent and all three are retried once

  @negative
  Scenario: A failed refresh redirects to sign-in
    Given POST /auth/refresh answers 401
    When a request gets 401
    Then the user is sent to "/sign-in" with the current path in "redirect"

  @negative
  Scenario: Tokens never reach local storage
    When the client runs a full sign-in flow in a test
    Then local storage holds no token or CSRF value

  @affected
  Scenario: Generated types track the contract
    When "npm run gen:api" runs
    Then "schema.d.ts" matches "api/openapi.yaml" and "check:api-drift" passes
