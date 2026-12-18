# docs: 05-AI-pipeline-product-AI.md § Context and retrieval (Chunking); 03-TDD.md § Background jobs (Index source); 12-Package-dependency-check.md (PyMuPDF licence)
# paths: apps/api/app/ingest/pdf.py, apps/api/app/ingest/docx.py, apps/api/app/ingest/text.py, apps/api/app/ingest/chunker.py, apps/api/tests/unit/ingest/, apps/api/tests/fixtures/sources/
# done: How to try it: run pytest apps/api/tests/unit/ingest/ (fake provider, recorded fixtures) and read the output for "A PDF becomes about 800 token chunks with 100 overlap and page locators". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: PyMuPDF is AGPL-3.0 or commercial. Keep the PDF parser behind an interface so the P6-SEC licence decision (OP-06) can swap it for pypdf.
@task:P2-SRC-05 @phase:2 @module:sources @feature:add-sources @area:ai @size:M
@depends:P2-SRC-04 @req:SRC-01 @nfr:NFR-09
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Parse documents into chunks with page locators
  As a product owner
  I want PDF, DOCX, Markdown and TXT requirement documents split by heading into passages that keep their page
  So that every later citation can point at "Trackonomy_RFP_v2.pdf p.12"

  @positive
  Scenario: A PDF becomes about 800 token chunks with 100 overlap and page locators
    Given "Trackonomy_RFP_v2.pdf" with 88 extractable items
    When the document is indexed
    Then chunks split by heading then to about 800 tokens with 100 overlap
    And the chunk from page 12 has locator "p.12"

  @positive
  Scenario: A DOCX keeps section numbers in the locator
    Given "Staffing_policy.docx" with sections 2 and 4
    When it is indexed
    Then chunks carry locators like "§2" and "§4"

  @negative
  Scenario: A corrupt PDF fails the source with a reason
    Given a truncated PDF
    When it is indexed
    Then the source is "failed" with the parser error and no partial chunks remain

  @affected
  Scenario: The Sources list shows the item count when indexing ends
    When indexing ends for "Trackonomy_RFP_v2.pdf"
    Then its row shows status "Extracted" and "88 items"
