# docs: 03-Tables-and-fields.md § Documents (requirements, trace_links); 02-ERD.md § Relationship rules; 08-Data-hierarchy.md § ID conventions, § Trace chain
# paths: apps/api/migrations/versions/0012_requirements_trace.py, apps/api/app/models/requirement.py, apps/api/app/models/trace_link.py, apps/api/tests/unit/models/test_requirements.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check requirements,trace_links with psql (\d) and run pytest apps/api/tests/unit/models/test_requirements.py.
@task:P2-REQ-01 @phase:2 @module:requirements @feature:generate-pd @area:data @size:M
@depends:P2-PD-01 @nfr:NFR-06
@table:requirements,trace_links @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate requirements and trace_links
  As a tech lead
  I want the requirement register and the polymorphic trace link tables
  So that every requirement and every source-to-test link is stored once and never reused

  @positive
  Scenario: A requirement stores code, module, statement and priority
    When "PD-REQ-014" "Escalate residual demand to recruitment" with priority "must" is inserted for version "PD r4"
    Then the row exists with status "draft"

  @negative
  Scenario: A reused code in one project is rejected
    Given "PD-REQ-014" exists
    When "PD-REQ-014" is inserted again in the same project
    Then the unique (project_id, code) constraint fails

  @negative
  Scenario: A duplicate trace link is rejected
    Given a link from source_chunk "S12" to "PD-REQ-014"
    When the same link is inserted again
    Then the unique (from_type, from_id, to_type, to_id) constraint fails

  @affected
  Scenario: Links can be marked stale and not_applicable with a note
    When a link is set to kind "not_applicable" with the note "Recorded 9 Dec: no AI pipeline needed"
    Then the row stores the note and a stale link keeps its history
