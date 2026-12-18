# docs: 05-AI-pipeline-product-AI.md § Skills and output checks; 10-Screen-summaries.md § 12 · Skills; 02-PRD.md § Skills
# paths: apps/api/app/pipelines/skills/defaults/, apps/api/tests/unit/skills/test_seed_specpack.py
# done: How to try it: run pytest apps/api/tests/unit/skills/test_seed_specpack.py (fake provider, recorded fixtures) and read the output for "The six Spec Pack skills exist at v1". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: The Skills screen shows 11 templates. The PRD also says one skill per artifact kind. Artifact skills are seeded here as one per kind group; confirm in OP-10.
@task:P3-SKILL-04 @phase:3 @module:skills @feature:configure-skills @area:ai @size:M
@depends:P2-SKL-02 @req:SK-01,SK-02 @nfr:NFR-06
@skills:llm-gateway-call,pytest-cases
Feature: Seed the Spec Pack and artifact skills
  As a workspace admin
  I want skills for the PRD, TDD, ADR log, product AI pipeline, engineering-agent pipeline and UX references seeded with every workspace
  So that Spec Pack sessions and generation work from reviewed instructions on day one

  @positive
  Scenario: The six Spec Pack skills exist at v1
    When a workspace is created
    Then skills "prd-writer", "tdd-writer", "adr-writer", "product-ai-writer", "agent-pipeline-writer" and "ux-references-writer" exist at v1 and active

  @positive
  Scenario: The artifact skills exist per kind group
    When I list skills
    Then "api-contract-writer", "data-model-writer" and the other artifact skills are present

  @negative
  Scenario: Re-running the seed does not duplicate skills
    When the seed runs twice
    Then each skill exists once

  @affected
  Scenario: Every skill lists its checks
    When I read "tdd-writer" v1
    Then the checks include "every section present" and "every requirement referenced"
