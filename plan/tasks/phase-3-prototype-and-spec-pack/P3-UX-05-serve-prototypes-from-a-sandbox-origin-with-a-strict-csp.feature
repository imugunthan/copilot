# docs: 03-TDD.md § Security and tenancy (Prototype sandbox); 08-Auth-and-access-model.md (or 15-Auth-and-access-model); prototype-sandbox.conf; 02-PRD.md AC-07
# paths: infra/prototype-sandbox.conf, infra/terraform/modules/sandbox/, apps/web/e2e/sandbox-isolation.spec.ts, docker-compose.yml
# done: How to try it: not visible in the app. Run it as described in its paths (infra/prototype-sandbox.conf) and check the first scenario: "The sandbox serves the file with CSP and sandbox headers"; the CI job or the compose stack shows the result.
# note: Local origin is a different port or host name so cookies and CORS differ, as in the compose file.
@task:P3-UX-05 @phase:3 @module:prototype @feature:review-prototype @area:infra @size:M
@depends:P3-UX-02,P0-DEV-01 @req:UX-02 @ac:AC-07 @nfr:NFR-10
@skills:task-bundle-workflow,rls-and-tenancy
Feature: Serve prototypes from a sandbox origin with a strict CSP
  As a tech lead
  I want uploaded HTML served from a different origin with sandbox and CSP headers
  So that its scripts cannot read the app's cookies or call its API

  @positive
  Scenario: The sandbox serves the file with CSP and sandbox headers
    When I request an uploaded prototype from the sandbox origin
    Then the response has "Content-Security-Policy" with "connect-src" and "default-src" limited and "X-Content-Type-Options: nosniff"

  @negative
  Scenario: AC-07: a script in the prototype cannot read the app cookies or call the API
    Given an uploaded HTML whose script reads document.cookie and fetches "/v1/projects"
    When it renders in the iframe
    Then the cookie is empty and the API call is blocked by CORS and CSP

  @negative
  Scenario: The app origin never serves uploaded HTML
    When I request the object path on the app origin
    Then the status is 404

  @affected
  Scenario: The iframe uses sandbox and no allow-same-origin
    When the viewer renders the prototype
    Then the iframe has sandbox="allow-scripts" and no "allow-same-origin"
