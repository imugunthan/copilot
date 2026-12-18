# docs: 15-Authentication.md § Audit; 01-OpenAPI-spec.md § Audit (listAuditEvents); 03-Tables-and-fields.md (audit_events)
# paths: apps/api/app/routers/audit.py, apps/api/app/services/audit_read.py, apps/api/tests/unit/audit/test_list.py, apps/api/tests/integration/test_audit_list.py
# done: How to try it: on the compose stack, call listAuditEvents from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Events list newest first with actor and action". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/audit/test_list.py.
@task:P5-AUDIT-01 @phase:5 @module:audit @feature:audit-log @area:backend @size:S
@depends:P1-AUDIT-02 @nfr:NFR-04
@api:listAuditEvents @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: List audit events with filters
  As a workspace admin
  I want to list audit events by actor, action and date
  So that I can answer who did what and when

  @positive
  Scenario: Events list newest first with actor and action
    When I GET /v1/audit-events?action=document.approved
    Then events list newest first with actor, target and time

  @negative
  Scenario: Only the workspace admin reads the log
    Given I am a "tech_lead"
    When I GET /v1/audit-events
    Then the status is 403

  @negative
  Scenario: Another workspace's events never appear
    When a member of "Acme" lists events
    Then none from "Reckonsys" appear

  @affected
  Scenario: Events never contain tokens, keys or file content
    When I list events for "agent_token.created" and "llm_key.saved"
    Then no secret value is in any field

  @integration
  Scenario: List on the compose stack
    When I approve a PD and list events
    Then "document_version.approved" appears
