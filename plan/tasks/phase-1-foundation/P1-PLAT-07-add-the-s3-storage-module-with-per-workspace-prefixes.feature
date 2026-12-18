# docs: 03-TDD.md § Security and tenancy (Tenant isolation); 04-Sample-env.md (Storage row); 09-Third-party-integrations.md (Amazon S3 row)
# paths: apps/api/app/integrations/s3.py, apps/api/tests/unit/integrations/test_s3.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/integrations/test_s3.py and read the first scenario: "Keys start with the workspace prefix". Its effect shows in the tasks that build on it.
@task:P1-PLAT-07 @phase:1 @module:platform @feature:platform @area:backend @size:S
@depends:P1-PLAT-01 @nfr:NFR-01
@skills:rls-and-tenancy,pytest-cases
Feature: Add the S3 storage module with per-workspace prefixes
  As an engineer
  I want one storage module that builds ws/<workspace_id>/ keys and presigned URLs for MinIO and S3
  So that files of one workspace can never be addressed from another

  @positive
  Scenario: Keys start with the workspace prefix
    When a storage key is built for the source "Staffing_policy.docx" in workspace "Reckonsys"
    Then it starts with "ws/" followed by the workspace id and "/sources/"

  @negative
  Scenario: A key outside the caller's prefix is refused
    Given the caller belongs to "Reckonsys"
    When a presigned read is requested for a key under the "Acme" prefix
    Then the module raises an error and no URL is signed

  @negative
  Scenario: A presigned URL expires
    Given PRESIGNED_URL_TTL_SECONDS is 900
    When the URL is used after 901 seconds
    Then MinIO answers 403

  @affected
  Scenario: Exports use the exports bucket and prototypes the prototypes bucket
    When keys are built for an export and a prototype
    Then they use "S3_BUCKET_EXPORTS" and "S3_BUCKET_PROTOTYPES" respectively
