# docs: 15-Authentication.md § Sign-in with OIDC, § Tests; 09-Third-party-integrations.md § Contracts with each provider (OIDC); 01-OpenAPI-spec.md § Auth
# paths: apps/api/app/security/oidc.py, apps/api/app/routers/auth.py, apps/api/tests/unit/auth/test_oidc.py, apps/api/tests/integration/test_oidc.py
# done: How to try it: on the compose stack, call startOidc,oidcCallback from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A valid code creates the session". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/auth/test_oidc.py.
# note: Tests use a local fake IdP; real Google and Microsoft clients are set per environment.
@task:P1-AUTH-03 @phase:1 @module:auth @feature:sign-in @area:backend @size:M
@depends:P1-AUTH-01 @nfr:NFR-04
@api:startOidc,oidcCallback @skills:fastapi-endpoint,contract-first-api,pytest-cases
Feature: Sign in with Google or Microsoft through OIDC and PKCE
  As a product owner
  I want to sign in with my Google or Microsoft account
  So that I use the identity my company already manages

  @positive
  Scenario: A valid code creates the session
    Given the fake IdP returns a verified email "karthik.s@reckonsys.com" and sub "g-1042"
    When I POST /v1/auth/oidc/callback with idp "google", code and state
    Then the status is 200 and a user with provider "google" and that sub exists

  @negative
  Scenario: Bad state, replayed code or unverified email are refused
    When the state does not match, the code was already used, or "email_verified" is false
    Then the callback answers 400 or 401 and creates no user

  @negative
  Scenario: An unknown IdP is a 400
    When I GET /v1/auth/oidc/github/start
    Then the status is 400

  @affected
  Scenario: First sign-in of an invited email joins the inviting workspace
    Given "karthik.s@reckonsys.com" was invited to "Reckonsys"
    When they sign in for the first time
    Then they hold a membership in "Reckonsys"

  @integration
  Scenario: Start and finish against the fake IdP
    When I GET /v1/auth/oidc/microsoft/start and follow the redirect
    Then the callback sets cookies and /v1/me returns the user
