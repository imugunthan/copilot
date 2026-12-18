# docs: 01-OpenAPI-spec.md § Documents; 02-PRD.md § Product Definition (item 3); 03-Tables-and-fields.md (document_versions)
# paths: apps/api/app/routers/documents.py, apps/api/app/services/documents.py, apps/api/app/schemas/documents.py, apps/api/tests/unit/documents/test_read.py, apps/api/tests/integration/test_documents_read.py
# done: How to try it: on the compose stack, call listDocuments,listVersions,getVersion from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Versions list newest first with status". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/documents/test_read.py.
@task:P2-PD-02 @phase:2 @module:product-definition @feature:review-and-approve-pd @area:backend @size:S
@depends:P2-PD-01,P1-AUTH-05 @req:SP-04
@api:listDocuments,listVersions,getVersion @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List documents and read their versions
  As a product owner
  I want to list the PD and Spec Pack documents with status and open any version
  So that I can review r5 next to the approved r4

  @positive
  Scenario: Versions list newest first with status
    Given "Human PD" has r4 approved and r5 draft
    When I GET /v1/documents/{id}/versions
    Then r5 comes first with "draft" and r4 second with "approved"

  @positive
  Scenario: One version returns its Markdown and inputs
    When I GET /v1/versions/{id} for "PD r5"
    Then the body has "contentMd", "skillVersion" "pd-writer v3", "model" and the checks

  @negative
  Scenario: A version of another workspace is a 404
    When a member of "Acme" GETs the version id
    Then the status is 404

  @affected
  Scenario: The Product definition screen can show revision chips
    When I GET /v1/projects/{id}/documents
    Then each document lists its current version and the approved one separately

  @integration
  Scenario: Read through the real API
    When I list and open versions on the compose stack after a generation
    Then the responses match the "DocumentVersion" schema
