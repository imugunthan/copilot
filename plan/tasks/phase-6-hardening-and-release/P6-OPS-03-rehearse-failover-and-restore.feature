# docs: 03-TDD.md § Environments, § Non-functional targets; docs/runbooks/
# paths: docs/runbooks/failover.md, docs/runbooks/restore.md, docs/runbooks/drill-results.md
# done: How to try it: not visible in the app. Run it as described in its paths (docs/runbooks/failover.md) and check the first scenario: "A restore from last night's backup finishes in under 1 hour"; the CI job or the compose stack shows the result.
@task:P6-OPS-03 @phase:6 @module:operations @feature:operate-in-production @area:infra @size:M
@depends:P6-OPS-02 @nfr:NFR-05
@skills:task-bundle-workflow
Feature: Rehearse failover and restore
  As a tech lead
  I want a database failover and a restore from backup rehearsed on staging with timings
  So that we meet 99.5% availability and restore in under 1 hour

  @positive
  Scenario: A restore from last night's backup finishes in under 1 hour
    When the restore runbook is run on staging
    Then the app is healthy again in under 1 hour with the Trackonomy seed intact

  @negative
  Scenario: A failed drill is recorded with the cause and a follow-up
    Given the failover takes 12 minutes
    When it is over the target
    Then drill-results.md names the cause and a follow-up task

  @affected
  Scenario: Jobs in flight at failover are retried, not lost
    When the failover happens during a generation job
    Then the job is retried and ends once
