# docs: 03-Tables-and-fields.md § Documents (documents, document_versions); schema.sql (documents_current_version_id_fk, document_versions_append_only); 04-ADR-log.md § ADR-007, ADR-008
# paths: apps/api/migrations/versions/0011_documents.py, apps/api/app/models/document.py, apps/api/tests/unit/models/test_documents.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check documents,document_versions with psql (\d) and run pytest apps/api/tests/unit/models/test_documents.py.
# note: spec_pack_revision_id is created without its foreign key here; P3-SPEC-01 adds it when spec_pack_revisions exists. The end schema equals schema.sql.
@task:P2-PD-01 @phase:2 @module:product-definition @feature:generate-pd @area:data @size:M
@depends:P2-SKL-01,P1-PROJ-01 @nfr:NFR-06
@table:documents,document_versions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate documents and document_versions
  As a tech lead
  I want the document and append-only version tables with the deferred current-version foreign key
  So that every PD and Spec Pack document is stored as immutable versions

  @positive
  Scenario: A document has many numbered versions
    When "human_pd" for "Trackonomy staffing" gets versions 1 to 5
    Then each is stored as r1 to r5 with its skill version and model

  @negative
  Scenario: Editing saved content is refused
    When I UPDATE "content_md" of "PD r4"
    Then the database raises "document_versions rows are append-only"

  @negative
  Scenario: Version numbers are unique per document
    When a second "r4" is inserted for the same document
    Then the unique (document_id, number) constraint fails

  @affected
  Scenario: Status can still move forward while content stays fixed
    When "PD r5" status moves from "generated" to "in_review" and "approved"
    Then the update succeeds and "approved_by" and "approved_at" are set
