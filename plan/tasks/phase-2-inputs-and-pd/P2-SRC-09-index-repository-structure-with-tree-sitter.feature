# docs: 05-AI-pipeline-product-AI.md § AI features (#1), § Context and retrieval (Chunking by symbol); 12-Package-dependency-check.md (tree-sitter)
# paths: apps/api/app/ingest/repo.py, apps/api/tests/unit/ingest/test_repo.py, apps/api/tests/fixtures/llm/code/
# done: How to try it: run pytest apps/api/tests/unit/ingest/test_repo.py (fake provider, recorded fixtures) and read the output for "Chunks are symbols with file:line locators". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-SRC-09 @phase:2 @module:sources @feature:add-sources @area:ai @size:M
@depends:P2-SRC-08,P1-LLM-03 @req:SRC-04
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Index repository structure with tree-sitter
  As a tech lead
  I want routes, models and modules extracted from the repository and summarised
  So that the TDD session can argue from the real code, not from guesses

  @positive
  Scenario: Chunks are symbols with file:line locators
    Given the fixture repository "trackonomy/platform" with 1,912 files
    When it is indexed
    Then chunks are functions, classes and routes with locators like "src/app.py:40"
    And the source shows "1,912 files indexed" and "23 items"

  @positive
  Scenario: The summary lists every top-level module
    When the repository summary is written
    Then it names every top-level module (the check passes)

  @negative
  Scenario: A parse error in one file does not fail the source
    Given one file has a syntax error
    When the repository is indexed
    Then that file is skipped and listed in the source details

  @affected
  Scenario: Agents may only read the repository if the workspace allows it
    Given "Let coding agents read the repository" is off
    When indexing ends
    Then repository chunks are marked unavailable to agent bundles
