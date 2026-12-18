# docs: 03-TDD.md § Security and tenancy (Audit); 07a-Best-practices-backend.md § Security and tenancy; 01-Product-Definition.md § Non-functional requirements (NFR-05)
# paths: apps/api/app/services/audit.py, apps/api/tests/unit/audit/test_audit_service.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/audit/test_audit_service.py and read the first scenario: "A service call writes who, what, when and which versions". Its effect shows in the tasks that build on it.
@task:P1-AUDIT-02 @phase:1 @module:audit @feature:platform @area:backend @size:S
@depends:P1-AUDIT-01,P1-PLAT-02 @nfr:NFR-05
@skills:fastapi-endpoint,pytest-cases,rls-and-tenancy
Feature: Write audit events from a single service
  As a tech lead
  I want one audit writer that every approval, generation, export, key change, member change and agent hand-off calls
  So that NFR-05 holds for every later module without each one inventing its own log

  @positive
  Scenario: A service call writes who, what, when and which versions
    When approve_version records "document_version.approved" for "PD r4" by Mugunthan C
    Then the event holds the user, the time, the document version and the skill version "pd-writer v3"

  @negative
  Scenario: Secrets never enter event metadata
    When a provider key change is audited
    Then the metadata holds "key_last4" and never the key

  @negative
  Scenario: A failed write fails the surrounding action
    Given the audit insert raises an error
    When a member is removed
    Then the removal is rolled back

  @affected
  Scenario: Agent hand-offs are recorded with the agent actor type
    When a task is sent to a coding agent
    Then an event with actor_type "agent" or "user" and action "task.sent" exists
