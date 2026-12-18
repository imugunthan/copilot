# docs: 16-Test-strategy.md § Traceability of tests; 06-AI-pipeline-engineering-agents.md § Quality gates
# paths: tools/trace-check/, apps/api/tests/conftest.py, apps/web/vitest.setup.ts, .github/workflows/ci.yml
# done: How to try it: run the suite yourself: apps/api/tests/conftest.py (journeys: npx playwright test apps/api/tests/conftest.py against the compose stack). It must pass for the phase gate.
# note: Marker names (req, ac) are an assumption (OP-30).
@task:P5-TRACE-04 @phase:5 @module:traceability @feature:traceability @area:test @size:M
@depends:P5-TRACE-01,P4-TASK-05 @req:TR-02 @nfr:NFR-06
@skills:pytest-cases,vitest-rtl-cases,task-bundle-workflow
Feature: Link tests to requirements for the release gate
  As a tech lead
  I want every Must requirement mapped to at least one automated test through a test marker
  So that gate G5 can prove every Must requirement traces to a test

  @positive
  Scenario: A test marked with PD-REQ-014 links to that requirement
    Given a test marked "req(PD-REQ-014)"
    When the trace check runs
    Then "PD-REQ-014" has a test link

  @negative
  Scenario: A Must requirement with no test fails the check in CI
    Given "PD-REQ-021" is a Must with no marked test
    When the trace check runs
    Then it exits non-zero and lists "PD-REQ-021"

  @affected
  Scenario: Should and Could without tests only warn
    Given "PD-REQ-044" is a Could with no test
    When the check runs
    Then it warns and exits zero
