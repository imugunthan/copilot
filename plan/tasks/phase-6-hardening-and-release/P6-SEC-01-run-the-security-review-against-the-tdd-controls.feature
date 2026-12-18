# docs: 03-TDD.md § Security and tenancy; 15-Authentication.md; 09-Third-party-integrations.md; 07a-Best-practices-backend.md § Security and tenancy
# paths: docs/security/review-v1.md, apps/api/tests/security/
# done: How to try it: run the suite yourself: apps/api/tests/security/ (journeys: npx playwright test apps/api/tests/security/ against the compose stack). It must pass for the phase gate.
@task:P6-SEC-01 @phase:6 @module:security @feature:harden-security @area:test @size:M
@depends:P5-CR-07,P4-AGENT-03,P3-UX-05 @nfr:NFR-02,NFR-03,NFR-04,NFR-05,NFR-10
@skills:rls-and-tenancy,task-bundle-workflow
Feature: Run the security review against the TDD controls
  As a tech lead
  I want a review of authentication, tenancy, encryption, uploads, prompt injection and the sandbox with a findings list
  So that release has no open high or critical finding

  @positive
  Scenario: The cross-tenant test suite passes for every table and every route
    When the suite runs as a member of "Acme" against "Reckonsys" ids
    Then every route returns 404 and no row is returned

  @negative
  Scenario: An open high finding blocks the release
    Given the review lists a high finding "open"
    When the release checklist runs
    Then it fails naming the finding

  @affected
  Scenario: Secrets are not present in logs, traces or audit events
    When the log scanner runs over a full journey
    Then no key, token or magic link appears
