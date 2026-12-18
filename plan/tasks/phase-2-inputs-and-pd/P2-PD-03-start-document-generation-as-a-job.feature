# docs: 01-OpenAPI-spec.md § Documents (generateDocument), § Example; 03-TDD.md § Background jobs (Generate document); 04-ADR-log.md § ADR-009
# paths: apps/api/app/routers/documents.py, apps/api/app/services/generation.py, apps/api/tests/unit/documents/test_generate.py, apps/api/tests/integration/test_generate.py
# done: How to try it: on the compose stack, call generateDocument from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Generate returns 202 with a job". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/documents/test_generate.py.
@task:P2-PD-03 @phase:2 @module:product-definition @feature:generate-pd @area:backend @size:M
@depends:P2-PD-02,P1-JOB-02,P1-PLAT-05 @req:PD-01,PD-02 @ac:AC-04 @nfr:NFR-09
@api:generateDocument @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy,celery-job
Feature: Start document generation as a job
  As a product owner
  I want to start generating the Human PD and AI PD after the clarification chat is closed
  So that generation runs in the background and returns a job I can follow

  @positive
  Scenario: Generate returns 202 with a job
    Given the PD clarification session is closed
    When I POST /v1/documents/{id}/generate with an Idempotency-Key
    Then the status is 202 with a "Job" of kind "generate_document" and status "queued"

  @negative
  Scenario: Generate while the session is open is a 409
    Given the clarification session is still open
    When I POST generate
    Then the status is 409 and the problem says to close the session first

  @negative
  Scenario: A reviewer cannot generate
    Given I am a "reviewer"
    When I POST generate
    Then the status is 403

  @affected
  Scenario: The same key returns the same job
    When I send the same Idempotency-Key within 24 hours
    Then the response is the first job and no second job is queued

  @integration
  Scenario: Generate and follow the job
    When I close the session, generate and follow the stream on the compose stack
    Then the job ends with a result "document_version:..."
