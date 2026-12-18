# docs: 03-Tables-and-fields.md § Engineering artifacts (artifacts, artifact_versions); schema.sql (artifacts_current_version_id_fk, artifact_versions_append_only)
# paths: apps/api/migrations/versions/0016_artifacts.py, apps/api/app/models/artifact.py, apps/api/tests/unit/models/test_artifacts.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check artifacts,artifact_versions with psql (\d) and run pytest apps/api/tests/unit/models/test_artifacts.py.
@task:P4-ART-01 @phase:4 @module:artifacts @feature:generate-artifacts @area:data @size:S
@depends:P3-SPEC-01 @nfr:NFR-06
@table:artifacts,artifact_versions @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate artifacts and artifact_versions
  As a tech lead
  I want the artifact and append-only artifact version tables with the deferred current-version foreign key
  So that each of the 17 artifacts keeps every generated version

  @positive
  Scenario: An artifact has numbered versions linked to a Spec Pack revision
    When "openapi" gets versions 1 and 2 built from "Spec Pack r3"
    Then both are stored and "current_version_id" points to v2

  @negative
  Scenario: Editing a saved version is refused
    When I UPDATE "content" of "openapi" v1
    Then the database raises "artifact_versions rows are append-only"

  @negative
  Scenario: An unknown kind is rejected
    When an artifact of kind "mystery" is inserted
    Then the enum "artifact_kind" rejects it

  @affected
  Scenario: One artifact per kind per project
    Given "openapi" exists for "Trackonomy staffing"
    When a second "openapi" is inserted
    Then the unique (project_id, kind) constraint fails
