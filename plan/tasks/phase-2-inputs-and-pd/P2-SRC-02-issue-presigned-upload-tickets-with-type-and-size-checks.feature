# docs: 01-OpenAPI-spec.md § Sources (createUpload); 03-TDD.md § Security and tenancy (Uploads); 07a-Best-practices-backend.md § Security and tenancy
# paths: apps/api/app/routers/sources.py, apps/api/app/services/uploads.py, apps/api/tests/unit/sources/test_uploads.py, apps/api/tests/integration/test_uploads.py
# done: How to try it: on the compose stack, call createUpload from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "A ticket points at the workspace prefix". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/sources/test_uploads.py.
# note: The prototype says "Max 200 MB per file"; the TDD and schema say 100 MB. Build 100 MB and raise OP-03.
@task:P2-SRC-02 @phase:2 @module:sources @feature:add-sources @area:backend @size:M
@depends:P2-SRC-01,P1-PLAT-07,P1-AUTH-05 @req:SRC-01 @nfr:NFR-01
@api:createUpload @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Issue presigned upload tickets with type and size checks
  As a product owner
  I want to upload requirement documents, transcripts and photos straight to storage with a short-lived ticket
  So that large files never pass through the API and stay under my workspace prefix

  @positive
  Scenario: A ticket points at the workspace prefix
    When I POST /v1/projects/{id}/uploads for "Staffing_policy.docx" of 412 KB
    Then the status is 201 and the "UploadTicket" key starts with "ws/<workspace id>/"

  @negative
  Scenario: Too large and wrong type are refused with 413 and 415
    When I request a ticket for a 101 MB file, and for "malware.exe"
    Then the answers are 413 and 415

  @negative
  Scenario: A reviewer cannot upload
    Given I am a "reviewer"
    When I request a ticket
    Then the status is 403

  @affected
  Scenario: A ticket never works for another project's sources
    When a ticket for "Trackonomy staffing" is registered under another workspace
    Then the registration fails with 404

  @integration
  Scenario: Upload to MinIO with a ticket
    When I request a ticket and PUT the file to the presigned URL on the compose stack
    Then the object exists under the workspace prefix in "copilot-local-sources"
