# docs: 05-AI-pipeline-product-AI.md § Skills and output checks; 10-Screen-summaries.md § 12 · Skills; 02-PRD.md § Skills; ux-screens/dark/12-Skills.png
# paths: apps/api/app/pipelines/skills/defaults/, apps/api/app/services/skills_seed.py, apps/api/tests/unit/skills/test_seed.py
# done: How to try it: run pytest apps/api/tests/unit/skills/test_seed.py (fake provider, recorded fixtures) and read the output for "A new workspace gets the PD skills at v1 and active". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
# note: The other six Spec Pack skills and impact-analyst are seeded in P3-SKILL-04 and P5-CR-03. The prototype binds 11 templates; the PRD also mentions one skill per artifact kind (OP-10).
@task:P2-SKL-02 @phase:2 @module:skills-seed @feature:configure-skills @area:ai @size:M
@depends:P2-SKL-01,P1-LLM-02 @req:SK-02 @nfr:NFR-06
@skills:llm-gateway-call,celery-job,pytest-cases
Feature: Seed the default skills for the Product Definition and question extraction
  As a workspace admin
  I want the PD skills pd-discovery, pd-writer, pd-analyst, register-builder and the question extractor created with every new workspace
  So that Sources and Product Definition work on day one with reviewed instructions

  @positive
  Scenario: A new workspace gets the PD skills at v1 and active
    When the workspace "Reckonsys" is created
    Then skills "pd-discovery", "pd-writer", "pd-analyst", "register-builder" and "question-extractor" exist at v1 with status "active"

  @positive
  Scenario: pd-discovery asks at most 5 questions, highest impact first
    When I read the instructions of "pd-discovery" v1
    Then they say to list conflicts, missing actors, missing exceptions and unreadable marks, offer 2 to 4 answers plus Skip, and never fill a gap by guessing

  @negative
  Scenario: Seeding twice does not create duplicates
    Given the defaults already exist
    When the seed runs again
    Then no new skill or version is created

  @affected
  Scenario: Each default records the checks its output must pass
    When I read "register-builder" v1
    Then its checks include "register parses against its schema" and "every requirement has a source or answer link"
