# docs: 13-Router-design.md § Routes (/sign-in, /auth/callback); 15-Authentication.md § Sign-in with OIDC, § Magic link; 04-Sample-env.md § Frontend variables (VITE_AUTH_PROVIDERS)
# paths: apps/web/src/routes/sign-in.tsx, apps/web/src/routes/auth.callback.tsx, apps/web/src/features/auth/
# done: How to try it: open the web app on the compose stack, then do the first scenario by hand: "The screen offers the providers in VITE_AUTH_PROVIDERS". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/auth/.
# note: Sign-in is not one of the 13 prototype boards; it follows the Midnight sign-in pattern. Open point OP-09.
@task:P1-SHELL-04 @phase:1 @module:web-shell @feature:sign-in @area:frontend @size:M
@depends:P1-SHELL-03,P1-AUTH-02,P1-AUTH-03 @nfr:NFR-04
@skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases
Feature: Build the sign-in screen and the OIDC callback route
  As a product owner
  I want to sign in with Google, Microsoft or my email
  So that I reach my workspace without a separate password

  @positive
  Scenario: The screen offers the providers in VITE_AUTH_PROVIDERS
    Given VITE_AUTH_PROVIDERS is "google,microsoft,email"
    When I open "/sign-in"
    Then I see "Continue with Google", "Continue with Microsoft" and an email field with "Send link"

  @positive
  Scenario: Sending a link confirms without revealing the account
    When I send a link for "nobody@example.com"
    Then I see "If this email can sign in, a link is on its way"

  @negative
  Scenario: A rate limit shows the wait
    Given the API answers 429 with Retry-After 60
    When I send a link
    Then the button is disabled and shows "Try again in 60 s"

  @negative
  Scenario: A bad callback shows the error and keeps email sign-in
    When "/auth/callback" is opened with a state the API refuses
    Then I see the error and the email sign-in field

  @affected
  Scenario: After sign-in I return to the saved redirect
    Given I opened "/w/reckonsys/p/trackonomy/tasks" while signed out
    When I sign in
    Then I land on that page
