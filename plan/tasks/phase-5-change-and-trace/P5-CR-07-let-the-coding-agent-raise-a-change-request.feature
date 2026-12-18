# docs: 06-AI-pipeline-engineering-agents.md § Repository rules, § Change requests from agents; 02-PRD.md § Change requests
# paths: apps/api/app/routers/agent.py, apps/api/app/services/agent_cr.py, apps/api/tests/unit/agent/test_cr.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/agent/test_cr.py and read the first scenario: "An agent raises a CR for its task". Its effect shows in the tasks that build on it.
# note: The contract has no separate agent operation. This reuses createChangeRequest with an agent token; confirm in OP-28.
@task:P5-CR-07 @phase:5 @module:change-requests @feature:change-requests @area:backend @size:S
@depends:P5-CR-02,P4-AGENT-03 @req:CR-01 @nfr:NFR-04
@skills:fastapi-endpoint,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Let the coding agent raise a change request
  As a coding agent
  I want to raise a change request when a task cannot be built as written
  So that a gap found while building is reviewed, not worked around

  @positive
  Scenario: An agent raises a CR for its task
    Given I hold a token for "Trackonomy staffing" and "TASK-221" is with the agent
    When I POST a change request with the reason "Spec says 48 hours but the OpenAPI has no field"
    Then the CR is created with raised-by the agent and linked to "TASK-221"

  @negative
  Scenario: An agent token cannot decide a CR
    When I POST a decision with an agent token
    Then the status is 403

  @negative
  Scenario: A CR for a task of another project is a 404
    When I raise against an "Acme" task
    Then the status is 404

  @affected
  Scenario: The task shows Blocked while its CR is open
    When the CR is submitted
    Then "TASK-221" shows "Blocked by CR"
