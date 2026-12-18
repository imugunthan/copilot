# docs: 15-Authentication.md § Magic link, § Tests; 09-Third-party-integrations.md (Amazon SES row); 04-Sample-env.md (Email row)
# paths: apps/api/app/security/magic_link.py, apps/api/app/integrations/ses.py, apps/api/app/routers/auth.py, apps/api/tests/unit/auth/test_magic_link.py, apps/api/tests/integration/test_magic_link.py
# done: How to try it: on the compose stack, call requestMagicLink,verifyMagicLink from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A valid link signs the user in". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/auth/test_magic_link.py.
@task:P1-AUTH-02 @phase:1 @module:auth @feature:sign-in @area:backend @size:M
@depends:P1-AUTH-01,P1-PLAT-05 @nfr:NFR-04
@api:requestMagicLink,verifyMagicLink @skills:fastapi-endpoint,contract-first-api,pytest-cases
Feature: Sign in with an emailed magic link
  As a product owner
  I want to sign in with my email when I have no Google or Microsoft account
  So that anyone invited to the workspace can get in

  @positive
  Scenario: A valid link signs the user in
    Given I requested a link for "mugunthan@reckonsys.com" and read it in Mailpit
    When I POST /v1/auth/magic-link/verify with its token
    Then the status is 200 with a "Session" and the cookies are set

  @negative
  Scenario: The request answers 202 for unknown emails too
    When I POST /v1/auth/magic-link for "nobody@example.com"
    Then the status is 202 and no account is revealed

  @negative
  Scenario: Expired, reused and unknown tokens are 401
    When I verify a token that is 16 minutes old, already used, or made up
    Then each answers 401

  @affected
  Scenario: Only the token hash is stored and a resend waits 60 seconds
    When a link is issued
    Then only the SHA-256 of the 32-byte token is stored
    And a second request within 60 seconds reuses the delay rule

  @integration
  Scenario: Request and verify on the compose stack
    When I request a link, open Mailpit at http://localhost:8025 and verify the token
    Then GET /v1/me returns my memberships
