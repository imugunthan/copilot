# docs: 06-AI-pipeline-engineering-agents.md § Build phases and gates; 04-ADR-log.md; 06-Branching-strategy.md § Release
# paths: docs/release/checklist-v1.md, docs/decisions/
# done: How to try it: run the suite yourself: docs/release/checklist-v1.md (journeys: npx playwright test docs/release/checklist-v1.md against the compose stack). It must pass for the phase gate.
@task:P6-REL-01 @phase:6 @module:release @feature:release-v1 @area:test @size:S
@depends:P6-SEC-01,P6-SEC-03,P6-A11Y-02,P6-PERF-01,P6-PERF-02,P6-PERF-03,P6-OPS-03 @nfr:NFR-07,NFR-08
@skills:task-bundle-workflow
Feature: Close the release checklist and the open ADRs
  As a tech lead
  I want a release checklist that names every gate, the NFR targets and the decisions still open
  So that v1.0.0 goes out only when every item is closed

  @positive
  Scenario: Every gate G0 to G6 and every NFR target has evidence
    When I read the checklist
    Then each gate and each target links to its evidence

  @negative
  Scenario: A Proposed ADR left open blocks the release
    Given ADR-004 is still "Proposed"
    When the checklist runs
    Then it fails naming "ADR-004"

  @affected
  Scenario: Open points still unresolved are listed with an owner
    When the checklist runs
    Then each open point shows its owner and decision date
