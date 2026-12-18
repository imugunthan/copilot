# docs: 01-OpenAPI-spec.md § Workspaces; 15-Authentication.md § OIDC (first sign-in of an invited email); 03-TDD.md § Security and tenancy (Audit)
# paths: apps/api/app/routers/workspaces.py, apps/api/app/services/members.py, apps/api/app/integrations/ses.py, apps/api/tests/unit/members/, apps/api/tests/integration/test_members.py
# done: How to try it: on the compose stack, call listMembers,inviteMember,updateMember,removeMember from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "Inviting a new email creates a membership and sends the invite". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/members/.
@task:P1-WS-03 @phase:1 @module:workspaces @feature:workspace-admin @area:backend @size:M
@depends:P1-WS-01,P1-AUTH-05,P1-AUDIT-02,P1-AUTH-02 @nfr:NFR-05
@api:listMembers,inviteMember,updateMember,removeMember @skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Invite, list, change and remove workspace members
  As a workspace admin
  I want to invite people by email, change their role and remove them
  So that only the right people see the client's work

  @positive
  Scenario: Inviting a new email creates a membership and sends the invite
    When the admin POSTs /v1/workspaces/{id}/members with "priya.r@trackonomy.example" and role "member"
    Then the status is 201
    And an invite email arrives in Mailpit

  @negative
  Scenario: A duplicate invite is a 409
    Given "priya.r@trackonomy.example" is already a member
    When the admin invites the same email
    Then the status is 409

  @negative
  Scenario: The last admin cannot be removed or demoted
    Given "Reckonsys" has exactly one admin
    When that admin is demoted to "member"
    Then the status is 409

  @negative
  Scenario: A member cannot invite
    Given I am a member without the admin role
    When I POST to /v1/workspaces/{id}/members
    Then the status is 403

  @affected
  Scenario: Member changes are audited and the invited user joins on first sign-in
    When a member is invited, changed and removed
    Then three "audit_events" rows exist for the workspace
    And a first sign-in of the invited email joins "Reckonsys"

  @integration
  Scenario: Invite through the real API
    Given I am signed in as the workspace admin on the compose stack
    When I invite, list, change and remove a member
    Then each response matches the "Member" schema
