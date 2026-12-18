# docs: 12-Package-dependency-check.md (PyMuPDF AGPL-3.0); 00-README.md (flags); 10-CI-pipeline.md
# paths: docs/decisions/pdf-parser-licence.md, apps/api/app/ingest/pdf.py, .github/workflows/ci.yml
# note: The decision is the user's: buy the commercial PyMuPDF licence or switch to pypdf (OP-06). This task builds whichever is chosen.
@task:P6-SEC-03 @phase:6 @module:security @feature:harden-security @area:infra @size:S
@depends:P2-SRC-05,P0-CI-03 @nfr:NFR-03
@skills:task-bundle-workflow,pytest-cases
Feature: Decide the PyMuPDF licence and finish secret scanning
  As a tech lead
  I want the PDF parser licence decided and a secret scan on every commit
  So that we ship no licence breach and no leaked key

  @positive
  Scenario: The chosen PDF parser passes the same chunking tests
    Given the decision is recorded
    When the PDF fixtures are indexed
    Then locators like "p.12" are the same as before

  @negative
  Scenario: An AGPL package without a licence decision fails the dependency check
    Given PyMuPDF is installed and no commercial licence is recorded
    When the dependency check runs
    Then CI fails naming "PyMuPDF AGPL-3.0"

  @affected
  Scenario: A committed test key is caught by the scanner
    Given a commit adds "sk-ant-test123"
    When the scan runs
    Then the job fails and the value is redacted in the log
