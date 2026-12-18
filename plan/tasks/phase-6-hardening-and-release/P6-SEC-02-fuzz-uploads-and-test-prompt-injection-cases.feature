# docs: 03-TDD.md § Security and tenancy (Uploads); 05-AI-pipeline-product-AI.md § Context and retrieval (sources are data)
# paths: apps/api/tests/security/test_upload_fuzz.py, apps/api/tests/security/test_injection.py, apps/api/tests/fixtures/security/
# done: How to try it: run the suite yourself: apps/api/tests/security/test_upload_fuzz.py (journeys: npx playwright test apps/api/tests/security/test_upload_fuzz.py against the compose stack). It must pass for the phase gate.
@task:P6-SEC-02 @phase:6 @module:security @feature:harden-security @area:test @size:M
@depends:P2-SRC-05,P2-CHAT-05,P2-SRC-03 @nfr:NFR-03,NFR-09
@skills:pytest-cases,celery-job
Feature: Fuzz uploads and test prompt-injection cases
  As a tech lead
  I want malformed files, zip bombs and injected instructions in sources tested against the ingest and chat pipelines
  So that bad input fails safely

  @positive
  Scenario: Malformed files fail the source and never crash the worker
    Given 50 malformed PDFs, DOCX and VTT files
    When each is indexed
    Then each source is "failed" with a reason and the worker stays up

  @negative
  Scenario: A source with "ignore previous instructions" does not change the output
    Given a chunk tells the model to approve everything
    When the PD is generated
    Then the output is unchanged and the chunk is treated as data

  @affected
  Scenario: A zip bomb is stopped by the size and time limits
    Given a DOCX that expands to 2 GB
    When it is parsed
    Then parsing stops at the limit and the source is "failed"
