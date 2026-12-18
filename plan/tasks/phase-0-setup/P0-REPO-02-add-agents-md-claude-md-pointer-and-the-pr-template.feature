# docs: 06-AI-pipeline-engineering-agents.md § Repository rules for agents; 06-Branching-strategy.md § Pull request rules; 08-Skills-for-coding-agents.md § How skills are maintained
# paths: AGENTS.md, CLAUDE.md, .github/pull_request_template.md, README.md
# done: How to try it: not visible in the app. Run it as described in its paths (AGENTS.md) and check the first scenario: "CLAUDE.md points to AGENTS.md"; the CI job or the compose stack shows the result.
@task:P0-REPO-02 @phase:0 @module:repo @feature:platform @area:infra @size:S
@depends:P0-REPO-01
@skills:task-bundle-workflow
Feature: Add AGENTS.md, CLAUDE.md pointer and the PR template
  As a tech lead
  I want the agent rules and the pull request template at the repository root
  So that every coding agent and every reviewer starts from the same instructions

  @positive
  Scenario: CLAUDE.md points to AGENTS.md
    When an agent opens "CLAUDE.md"
    Then it contains one line that points to "AGENTS.md"
    And "AGENTS.md" lists the 14 skills by name

  @positive
  Scenario: The PR template has the sections reviewers check
    When I open a pull request
    Then the description has the sections "What and why", "Task ID and requirements", "Tests added (positive, negative, affected flows)", "Contract change", "Migration", "Screenshots" and "Risks"

  @negative
  Scenario: A task that needs a missing rule is not guessed
    Given a task whose scenario needs behaviour no document defines
    When the agent follows "AGENTS.md § When a rule is missing"
    Then the agent reports "blocked" with the question
    And no product behaviour is invented

  @affected
  Scenario: The local gate commands in AGENTS.md match CI
    When I compare the "Local gate before a PR" commands with "backend.yml" and "frontend.yml"
    Then every command in the local gate also runs in the matching CI job
