# docs: 06-Branching-strategy.md § Release; README.md; 00-README.md
# paths: CHANGELOG.md, docs/, README.md
# done: How to try it: not visible in the app. Run it as described in its paths (CHANGELOG.md) and check the first scenario: "The notes list features by module and the changes to the contract"; the CI job or the compose stack shows the result.
@task:P6-REL-02 @phase:6 @module:release @feature:release-v1 @area:infra @size:S
@depends:P6-REL-01
@skills:task-bundle-workflow
Feature: Write the release notes and sync the docs
  As a product owner
  I want release notes and the handover documents updated to what was built
  So that the docs match the product we ship

  @positive
  Scenario: The notes list features by module and the changes to the contract
    When I read the release notes
    Then they list changes by module and by phase and any change to openapi.yaml or schema.sql

  @negative
  Scenario: A doc that disagrees with the code is listed, not ignored
    Given the OpenAPI doc says "pnpm gen:api" and the repo uses npm
    When the docs are synced
    Then it is fixed or listed under known differences

  @affected
  Scenario: The status report shows every task done
    When I run the status report
    Then it shows every task "done" and every gate passed
