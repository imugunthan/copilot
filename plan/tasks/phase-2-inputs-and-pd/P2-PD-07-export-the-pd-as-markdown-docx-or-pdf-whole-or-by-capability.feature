# docs: 02-PRD.md § Product Definition (item 5), AC-06; 03-TDD.md § Background jobs (Export); 01-OpenAPI-spec.md § Documents (exportDocument); ux-screens/states/04b-PD-export-dialog.png
# paths: apps/api/app/routers/documents.py, apps/api/app/worker/tasks/export.py, apps/api/app/services/exports.py, apps/api/tests/unit/exports/, apps/api/tests/integration/test_export.py
# done: How to try it: on the compose stack, call exportDocument from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "AC-06: one file per capability as DOCX downloads as a zip of 6". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/exports/.
# note: The prototype export dialog offers Markdown or JSON for the register and no DOCX or PDF choice, and a Manifest.md. The PRD and AC-06 require DOCX and PDF. OP-15.
@task:P2-PD-07 @phase:2 @module:product-definition @feature:export-pd @area:backend @size:M
@depends:P2-PD-02,P1-PLAT-07 @req:PD-05 @ac:AC-06 @nfr:NFR-06
@api:exportDocument @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Export the PD as Markdown, DOCX or PDF, whole or by capability
  As a product owner
  I want to export the approved PD as one file or one file per capability in Markdown, DOCX or PDF
  So that I can share the PD with the client in the format they use

  @positive
  Scenario: AC-06: one file per capability as DOCX downloads as a zip of 6
    Given an approved PD with 6 capabilities
    When I POST /v1/documents/{id}/export with scope "by_capability" and format "docx"
    Then the job result is a signed URL, valid 15 minutes, for a zip with 6 DOCX files

  @positive
  Scenario: The folder holds Manifest.md and the three PD files
    When I export the whole PD r5 as Markdown
    Then the zip "Trackonomy-staffing_PD-r5/" holds "Manifest.md", "PD_Human.md", "PD_AI.md" and "Requirements_Register.md"

  @negative
  Scenario: An unknown format is a 422
    When I export with format "rtf"
    Then the status is 422

  @negative
  Scenario: A document of another workspace is a 404
    When a member of "Acme" exports the document id
    Then the status is 404

  @affected
  Scenario: Exports are audited and the link expires
    When an export completes
    Then an audit event "document.exported" exists and the URL stops working after 15 minutes

  @integration
  Scenario: Export a PD on the compose stack
    When I export as Markdown and follow the job
    Then the signed MinIO URL downloads the zip
