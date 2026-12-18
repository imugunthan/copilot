# docs: 05-AI-pipeline-product-AI.md § Context and retrieval (Chunking); 01-Product-Definition.md § Requirement register (SRC-02); 12-Package-dependency-check.md (webvtt-py)
# paths: apps/api/app/ingest/transcript.py, apps/api/tests/unit/ingest/test_transcript.py, apps/api/tests/fixtures/sources/discovery_call_03_dec.vtt
# done: How to try it: run pytest apps/api/tests/unit/ingest/test_transcript.py (fake provider, recorded fixtures) and read the output for "Speaker turns group to about 800 tokens with a start time". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-SRC-06 @phase:2 @module:sources @feature:add-sources @area:ai @size:S
@depends:P2-SRC-04 @req:SRC-02
@skills:celery-job,pytest-cases
Feature: Parse transcripts with speaker and time locators
  As a product owner
  I want meeting transcripts in TXT, VTT and DOCX indexed with who spoke and when
  So that an open question can cite "Discovery call 03 Dec 14:22"

  @positive
  Scenario: Speaker turns group to about 800 tokens with a start time
    Given "Discovery call 03 Dec.vtt" with 37 extracted items
    When it is indexed
    Then each chunk has locator like "14:22" and keeps the speaker names

  @negative
  Scenario: A VTT with broken timestamps fails with the line number
    Given a cue with "25:99:00"
    When it is parsed
    Then the source is "failed" and the reason names the cue line

  @negative
  Scenario: An empty transcript yields no chunks and a clear status
    Given a transcript with no speech
    When it is indexed
    Then the source is "failed" with "no text found"

  @affected
  Scenario: A transcript question later cites its time
    When a question is raised from the 14:22 chunk
    Then the question row shows source "Discovery call 03 Dec" and locator "14:22"
