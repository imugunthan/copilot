# docs: 10-CI-pipeline.md § Deploy workflow, § Files the team creates with the first tasks; 06-Branching-strategy.md § Branches
# paths: infra/scripts/run-migrations.sh, infra/scripts/deploy-services.sh, .github/workflows/deploy.yml
# done: How to try it: not visible in the app. Run it as described in its paths (infra/scripts/run-migrations.sh) and check the first scenario: "The scripts dry-run for each environment"; the CI job or the compose stack shows the result.
# note: Real AWS roles and Terraform come in P6-OPS tasks; here the scripts run in dry-run mode.
@task:P0-CI-05 @phase:0 @module:ci @feature:release @area:infra @size:S
@depends:P0-CI-01,P0-CI-03 @nfr:NFR-12
@skills:task-bundle-workflow
Feature: Add the deploy scripts and lint the deploy workflow
  As a tech lead
  I want infra/scripts/run-migrations.sh and deploy-services.sh in place and the three workflows passing actionlint
  So that the deploy pipeline can be dry-run before any AWS account exists

  @positive
  Scenario: The scripts dry-run for each environment
    When I run "infra/scripts/run-migrations.sh dev copilot-api:test --dry-run"
    Then it prints the one-off ECS task it would start

  @negative
  Scenario: An unknown environment is refused
    When I run "infra/scripts/deploy-services.sh qa copilot-api:test api"
    Then it exits non-zero with "unknown environment qa"

  @negative
  Scenario: Production needs the manual approval environment
    Given the tag "v1.0.0" is pushed
    When the "deploy" workflow resolves its target
    Then the target is "production" and the job waits for approval

  @affected
  Scenario: actionlint passes for all three workflows
    When I run actionlint on "backend.yml", "frontend.yml" and "deploy.yml"
    Then no findings are reported
