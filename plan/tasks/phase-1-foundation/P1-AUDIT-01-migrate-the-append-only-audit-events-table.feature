# docs: 03-Tables-and-fields.md § Platform (audit_events), § Rules (append-only); schema.sql (audit_events_append_only)
# paths: apps/api/migrations/versions/0005_audit_events.py, apps/api/app/models/audit_event.py, apps/api/tests/unit/models/test_audit.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check audit_events with psql (\d) and run pytest apps/api/tests/unit/models/test_audit.py.
@task:P1-AUDIT-01 @phase:1 @module:audit @feature:platform @area:data @size:S
@depends:P1-WS-01 @nfr:NFR-05
@table:audit_events @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate the append-only audit_events table
  As a tech lead
  I want an audit table that can be inserted into and never updated
  So that approvals, key changes and hand-offs leave a permanent trail

  @positive
  Scenario: An event inserts with actor, action and target
    When an event with actor_type "user", action "document_version.approved" and target "PD r4" is inserted
    Then the row exists with "at" set

  @negative
  Scenario: An update is refused by the trigger
    When I UPDATE an audit_events row
    Then the database raises "audit_events rows are append-only"

  @negative
  Scenario: An unknown actor type is rejected
    When an event with actor_type "robot" is inserted
    Then the CHECK constraint fails

  @affected
  Scenario: Events of other workspaces are invisible
    Given events in "Reckonsys" and "Acme"
    When I query with the "Reckonsys" workspace set
    Then only its events are returned
