# docs: 03-Tables-and-fields.md § Change requests (change_requests, cr_impacts); 08-Data-hierarchy.md § ID conventions (CR-007); schema.sql (change_requests_tenant)
# paths: apps/api/migrations/versions/0019_change_requests.py, apps/api/app/models/change_request.py, apps/api/tests/unit/models/test_change_requests.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check change_requests,cr_impacts with psql (\d) and run pytest apps/api/tests/unit/models/test_change_requests.py.
@task:P5-CR-01 @phase:5 @module:change-requests @feature:change-requests @area:data @size:M
@depends:P4-TASK-01,P4-ART-01 @nfr:NFR-06
@table:change_requests,cr_impacts @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate change_requests and cr_impacts
  As a tech lead
  I want tables for change requests and their impact rows by item type
  So that every approved change can be traced to what it touched

  @positive
  Scenario: A change request targets a version and stores its impact rows
    When "CR-007" "Escalate to recruitment after 48 hours" targets "PD r4" with 4 impact rows for tables, APIs, tasks and tests
    Then the rows are stored with status "submitted"

  @negative
  Scenario: A request without a target version is rejected
    When a change request is inserted with no "target_version_id"
    Then the NOT NULL constraint fails

  @negative
  Scenario: A duplicate code in one project is rejected
    Given "CR-007" exists
    When another "CR-007" is inserted
    Then the unique constraint fails

  @affected
  Scenario: An impact row type must be one of the known item types
    When an impact row of type "page" is inserted
    Then the enum rejects it
