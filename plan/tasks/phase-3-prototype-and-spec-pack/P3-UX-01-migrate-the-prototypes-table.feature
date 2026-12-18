# docs: 03-Tables-and-fields.md § Prototypes (prototypes); schema.sql (prototypes_tenant)
# paths: apps/api/migrations/versions/0013_prototypes.py, apps/api/app/models/prototype.py, apps/api/tests/unit/models/test_prototypes.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check prototypes with psql (\d) and run pytest apps/api/tests/unit/models/test_prototypes.py.
@task:P3-UX-01 @phase:3 @module:prototype @feature:review-prototype @area:data @size:S
@depends:P2-PD-01 @nfr:NFR-10
@table:prototypes @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate the prototypes table
  As a tech lead
  I want a prototypes table for linked and uploaded prototypes with their screens and flows
  So that the prototype can be shown, shared and used in Spec Pack generation

  @positive
  Scenario: A linked prototype stores its URL and extracted screens
    When a "link" prototype "https://prototype.trackonomy.example/staffing" with 13 screens is inserted
    Then the row exists with its "screens" and "flows" JSON

  @negative
  Scenario: A link prototype without a URL is rejected
    When a prototype of kind "link" has no "url"
    Then the CHECK constraint fails

  @negative
  Scenario: An uploaded prototype without an object key is rejected
    When a prototype of kind "upload" has no "storage_key"
    Then the CHECK constraint fails

  @affected
  Scenario: Only one active prototype per project
    Given an active prototype exists
    When a second active one is inserted
    Then the partial unique index fails
