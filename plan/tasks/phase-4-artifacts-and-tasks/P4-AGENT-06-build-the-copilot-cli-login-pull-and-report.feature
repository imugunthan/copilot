# docs: 06-AI-pipeline-engineering-agents.md § Task bundle; 02-PRD.md § Tasks (item 6); 08-Skills-for-coding-agents.md
# paths: tools/copilot-cli/, tools/copilot-cli/tests/
# done: How to try it: no screen or endpoint of its own; run pytest tools/copilot-cli/tests/ and read the first scenario: "Pull writes the bundle files into the repository". Its effect shows in the tasks that build on it.
# note: The CLI location is not in the repository layout (OP-26). Assumed: tools/copilot-cli, Python, run with an agent token.
@task:P4-AGENT-06 @phase:4 @module:agent @feature:run-coding-agent @area:backend @size:M
@depends:P4-AGENT-05 @req:TK-06
@skills:task-bundle-workflow,pytest-cases
Feature: Build the copilot CLI: login, pull and report
  As a coding agent
  I want a command line tool with pull and report commands
  So that I run "copilot pull r4 --task TASK-211" and get the bundle in my repository

  @positive
  Scenario: Pull writes the bundle files into the repository
    Given a valid token in the environment
    When I run "copilot pull r4 --task TASK-211"
    Then the task file, artifact files and skills are written under ".copilot/TASK-211/"

  @negative
  Scenario: A bad token prints a clear message and exits non-zero
    Given an expired token
    When I run "copilot pull r4 --task TASK-211"
    Then it prints "Token expired" and exits with code 1

  @negative
  Scenario: A Blocked task prints the waiting task
    When I pull "TASK-213" while "TASK-212" is not Implemented
    Then it prints "Blocked by TASK-212"

  @affected
  Scenario: Report sends the PR and test counts
    When I run "copilot report TASK-211 --pr <url> --passed 12 --failed 0"
    Then the API receives "implemented"
