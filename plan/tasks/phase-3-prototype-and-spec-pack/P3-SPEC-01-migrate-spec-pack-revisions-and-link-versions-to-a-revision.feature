# docs: 03-Tables-and-fields.md § Documents (spec_pack_revisions); schema.sql (spec_pack_revisions_pd_version_id_fk, document_versions_spec_pack_revision_fk); 08-Data-hierarchy.md § Versioning
# paths: apps/api/migrations/versions/0015_spec_pack_revisions.py, apps/api/app/models/spec_pack.py, apps/api/tests/unit/models/test_spec_pack.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check spec_pack_revisions with psql (\d) and run pytest apps/api/tests/unit/models/test_spec_pack.py.
# note: Adds the FK on document_versions.spec_pack_revision_id left open in P2-PD-01.
@task:P3-SPEC-01 @phase:3 @module:spec-pack @feature:generate-spec-pack @area:data @size:M
@depends:P2-PD-01,P3-DEC-01 @nfr:NFR-06
@table:spec_pack_revisions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate spec_pack_revisions and link versions to a revision
  As a tech lead
  I want the Spec Pack revision table and the foreign key from document versions
  So that the six documents form one numbered Spec Pack

  @positive
  Scenario: A revision records the PD version it was built from
    When "Spec Pack r3" is inserted with pd_version "PD r4" and status "published"
    Then the row exists and its six document versions can point at it

  @negative
  Scenario: A revision without a PD version is rejected
    When a revision is inserted with no "pd_version_id"
    Then the NOT NULL constraint fails

  @negative
  Scenario: Revision numbers are unique per project
    Given "r3" exists
    When another "r3" is inserted
    Then the unique (project_id, number) constraint fails

  @affected
  Scenario: Only one candidate revision per project
    Given "r4" is a candidate
    When a second candidate is inserted
    Then the partial unique index fails
