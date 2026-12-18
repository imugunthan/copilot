# docs: 03-TDD.md § Environments; 11-Docker-setup.md; 04-Sample-env.md; 04-ADR-log.md § ADR-001
# paths: infra/terraform/, infra/terraform/envs/prod/
# why-large: One module set (network, ECS, RDS, Redis, S3, KMS) that is one reviewable plan; splitting leaves unusable partial environments.
# done: How to try it: not visible in the app. Run it as described in its paths (infra/terraform/) and check the first scenario: "A plan for production has no unexpected change and applies cleanly on staging"; the CI job or the compose stack shows the result.
# note: RDS has no pg_uuidv7 (OP-04); IDs must come from the app or an allowed extension.
@task:P6-OPS-01 @phase:6 @module:operations @feature:operate-in-production @area:infra @size:L
@depends:P0-DEV-03,P5-EVAL-02,P3-UX-05 @nfr:NFR-04,NFR-05
@skills:task-bundle-workflow
Feature: Provision production with Terraform
  As a tech lead
  I want the production environment in Terraform: ECS Fargate, RDS Postgres with pgvector, Redis, S3, KMS and the sandbox origin
  So that release uses the same code that staging uses

  @positive
  Scenario: A plan for production has no unexpected change and applies cleanly on staging
    When terraform plan runs on staging
    Then it shows only the declared resources

  @negative
  Scenario: A public bucket or open security group fails the policy check
    Given a bucket with public access
    When the policy check runs
    Then CI fails

  @affected
  Scenario: Database and bucket are encrypted with the workspace KMS key
    When the resources are inspected
    Then both use KMS and backups are on
