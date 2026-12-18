# docs: 05-AI-pipeline-product-AI.md § Context and retrieval (Embeddings, Retrieval, Citations); 07a-Best-practices-backend.md § Performance targets; 04-ADR-log.md § ADR-003
# paths: apps/api/app/pipelines/retrieval.py, apps/api/app/ingest/embed.py, apps/api/tests/unit/pipelines/test_retrieval.py
# done: How to try it: run pytest apps/api/tests/unit/pipelines/test_retrieval.py (fake provider, recorded fixtures) and read the output for "Retrieval returns 12 chunks after reciprocal rank fusion and rerank". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P2-SRC-10 @phase:2 @module:sources @feature:add-sources @area:ai @size:M
@depends:P2-SRC-05,P1-LLM-03 @nfr:NFR-07
@skills:celery-job,llm-gateway-call,pytest-cases
Feature: Embed chunks and retrieve with hybrid search and rerank
  As a tech lead
  I want embeddings per chunk and a retrieval service that merges vector and full-text search then reranks to 12
  So that every prompt is built from the most relevant cited passages

  @positive
  Scenario: Retrieval returns 12 chunks after reciprocal rank fusion and rerank
    Given 214 chunks are indexed for "Trackonomy staffing"
    When retrieval runs for the area "escalation approval"
    Then 24 candidates are merged by reciprocal rank fusion and reranked to the 12 most relevant
    And each chunk has an id like "S12"

  @negative
  Scenario: Chunks of removed sources are not returned
    Given "Staffing_policy.docx" is removed
    When retrieval runs
    Then none of its chunks appear

  @negative
  Scenario: Another workspace's chunks are never returned
    Given "Acme" has chunks about the same topic
    When "Reckonsys" runs retrieval
    Then no "Acme" chunk appears

  @affected
  Scenario: Changing the embedding model re-embeds in the background
    When the admin changes the "embeddings" model
    Then an "ingest" job re-embeds the workspace and chunks without embeddings are not retrieved until done
