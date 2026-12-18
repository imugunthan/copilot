# docs: 03-TDD.md § Security and tenancy (Uploads); 09-Third-party-integrations.md (ClamAV row); 07a-Best-practices-backend.md § Security and tenancy
# paths: apps/api/app/integrations/clamav.py, apps/api/app/ingest/scan.py, apps/api/tests/unit/ingest/test_scan.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/ingest/test_scan.py and read the first scenario: "A clean file moves on to parsing". Its effect shows in the tasks that build on it.
@task:P2-SRC-03 @phase:2 @module:sources @feature:add-sources @area:backend @size:S
@depends:P2-SRC-02,P1-JOB-02 @req:SRC-01 @nfr:NFR-03
@skills:celery-job,rls-and-tenancy,pytest-cases
Feature: Scan uploads with ClamAV and check type by content
  As a tech lead
  I want every upload scanned for viruses and checked by content before parsing
  So that a malicious file never reaches a parser

  @positive
  Scenario: A clean file moves on to parsing
    Given "Staffing_policy.docx" is a real DOCX and ClamAV reports it clean
    When the scan step runs
    Then the source stays "queued" for parsing

  @negative
  Scenario: An EICAR test file is rejected and the source Failed
    Given the file contains the EICAR test string
    When the scan step runs
    Then the source status is "failed" with "virus detected" and no chunks are written

  @negative
  Scenario: The scanner being down fails closed
    Given ClamAV is unreachable
    When the scan step runs
    Then the file is rejected for now and the job retries rather than parsing it

  @affected
  Scenario: A PDF renamed to .docx is refused by content type
    Given a PDF uploaded with the name "notes.docx"
    When the type is checked with libmagic
    Then the source is "failed" with "type does not match"
