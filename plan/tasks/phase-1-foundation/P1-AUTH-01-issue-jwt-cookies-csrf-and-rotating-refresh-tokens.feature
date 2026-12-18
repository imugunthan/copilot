# docs: 15-Authentication.md § Tokens and cookies, § Tests; 03-TDD.md § Security and tenancy (Authentication); 01-OpenAPI-spec.md § Auth
# paths: apps/api/app/security/jwt.py, apps/api/app/security/csrf.py, apps/api/app/routers/auth.py, apps/api/app/services/sessions.py, apps/api/tests/unit/auth/, apps/api/tests/integration/test_session.py
# done: Security-sensitive: reviewed by the tech lead
# done: How to try it: on the compose stack, call refreshSession,logout from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Refresh rotates the token and issues a new access token". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/auth/.
@task:P1-AUTH-01 @phase:1 @module:auth @feature:sign-in @area:backend @size:M
@depends:P1-PLAT-02,P1-PLAT-05,P1-WS-01 @nfr:NFR-04
@api:refreshSession,logout @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Issue JWT cookies, CSRF and rotating refresh tokens
  As a product owner
  I want a session that stays signed in for 30 days with a 15 minute access token
  So that I do not sign in again every few minutes and a stolen refresh token is detected

  @positive
  Scenario: Refresh rotates the token and issues a new access token
    Given I hold a valid "copilot_rt" cookie
    When I POST /v1/auth/refresh
    Then the status is 200 and "copilot_at" and a new "copilot_rt" are set with HttpOnly, Secure and SameSite=Lax

  @negative
  Scenario: Reusing an old refresh token revokes the whole session
    Given a refresh token was already rotated
    When the old token is sent again
    Then the status is 401
    And the session is revoked and the newest refresh token stops working

  @negative
  Scenario: A write without the CSRF header is a 403
    When I POST /v1/projects without "X-CSRF-Token"
    Then the status is 403
    And a GET without the header still works

  @affected
  Scenario: Logout clears the cookies and the session
    When I POST /v1/auth/logout
    Then the status is 204 and both cookies are cleared
    And GET /v1/me answers 401

  @integration
  Scenario: Rotate and revoke through the real API
    Given I signed in on the compose stack
    When I refresh twice and replay the first token
    Then the replay answers 401
