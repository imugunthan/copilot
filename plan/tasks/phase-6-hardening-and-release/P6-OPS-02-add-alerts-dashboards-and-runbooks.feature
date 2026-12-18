# docs: 03-TDD.md § Observability; 07a-Best-practices-backend.md § Logging and tracing
# paths: infra/terraform/modules/alerts/, docs/runbooks/
# done: How to try it: not visible in the app. Run it as described in its paths (infra/terraform/modules/alerts/) and check the first scenario: "Each alert links to a runbook"; the CI job or the compose stack shows the result.
@task:P6-OPS-02 @phase:6 @module:operations @feature:operate-in-production @area:infra @size:M
@depends:P6-OPS-01,P1-PLAT-05 @nfr:NFR-05
@skills:task-bundle-workflow
Feature: Add alerts, dashboards and runbooks
  As a tech lead
  I want alerts for errors, latency, queue depth and budget, and a runbook for each
  So that the on-call person knows what to do at 3 a.m.

  @positive
  Scenario: Each alert links to a runbook
    When I list the alerts
    Then each has a runbook link and an owner

  @negative
  Scenario: A silent queue backlog pages after 10 minutes
    Given 500 jobs wait for 10 minutes
    When the alarm evaluates
    Then it fires

  @affected
  Scenario: Dashboards show p95 latency, error rate and job failures per kind
    When I open the dashboard
    Then these panels show data from staging
