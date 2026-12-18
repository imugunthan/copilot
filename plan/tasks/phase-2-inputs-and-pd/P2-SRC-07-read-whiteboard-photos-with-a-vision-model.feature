# docs: 05-AI-pipeline-product-AI.md § AI features (#1 Source understanding), § Model routing (Vision); 10-Screen-summaries.md § 03 · Sources
# paths: apps/api/app/ingest/image.py, apps/api/tests/unit/ingest/test_image.py, apps/api/tests/fixtures/llm/vision/
# done: How to try it: run pytest apps/api/tests/unit/ingest/test_image.py (fake provider, recorded fixtures) and read the output for "A photo gets a text and diagram description". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-SRC-07 @phase:2 @module:sources @feature:add-sources @area:ai @size:M
@depends:P2-SRC-04,P1-LLM-03 @req:SRC-03 @nfr:NFR-09
@skills:llm-gateway-call,celery-job,pytest-cases
Feature: Read whiteboard photos with a vision model
  As a product owner
  I want whiteboard photos turned into text and a diagram description with unclear marks flagged
  So that drawings are part of the sources and unreadable marks become open questions

  @positive
  Scenario: A photo gets a text and diagram description
    Given "Whiteboard_process_1.jpg" and the fake vision fixture
    When the photo is indexed
    Then a chunk holds the extracted text and the diagram structure
    And the source shows "14 items"

  @positive
  Scenario: Unclear marks are counted and shown
    Given "Whiteboard_process_2.jpg" has 6 unclear marks
    When it is indexed
    Then its status shows "6 marks unclear" and each mark has a locator

  @negative
  Scenario: HEIC and PNG are accepted but other image types are refused
    When I register a ".bmp" photo
    Then the status is 415

  @affected
  Scenario: Photos are skipped if the vision model has no provider
    Given no provider is set for the "vision" task type
    When a photo is registered
    Then the source is "failed" with "No vision model configured" and the Sources screen links to LLM providers
