# docs: 03-Tables-and-fields.md § Sources and questions (sources, source_chunks); 04-ADR-log.md § ADR-003
# paths: apps/api/migrations/versions/0009_sources.py, apps/api/app/models/source.py, apps/api/tests/unit/models/test_sources.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check sources,source_chunks with psql (\d) and run pytest apps/api/tests/unit/models/test_sources.py.
# note: ADR-003 (pgvector) is Proposed; see OP-02. The column is vector(1536); the dimension follows the workspace embedding model.
@task:P2-SRC-01 @phase:2 @module:sources @feature:add-sources @area:data @size:M
@depends:P1-PROJ-01 @nfr:NFR-01
@table:sources,source_chunks @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate sources and source_chunks with HNSW and full-text indexes
  As a tech lead
  I want the source and chunk tables with a vector column, an HNSW index and a generated tsvector
  So that uploads can be indexed and searched by meaning and by words

  @positive
  Scenario: A chunk stores its locator, text and embedding
    When a chunk "p.12" of "Trackonomy_RFP_v2.pdf" is inserted with an embedding
    Then the row exists and the "tsv" column is generated from its text

  @negative
  Scenario: A repository source needs a repo url and a file source must not have one
    When a "repository" source is inserted without "repo_url"
    Then the CHECK constraint fails

  @negative
  Scenario: A file over 100 MB is rejected
    When a source is inserted with size_bytes 104857601
    Then the CHECK on 104857600 fails

  @affected
  Scenario: Soft delete hides a source from the active index
    When "removed_at" is set on "Staffing_policy.docx"
    Then the partial index "WHERE removed_at IS NULL" no longer contains it and its chunks remain for history
