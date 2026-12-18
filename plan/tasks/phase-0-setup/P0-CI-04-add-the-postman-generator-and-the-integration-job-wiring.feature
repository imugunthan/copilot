# docs: 17-Postman-collection.md § What every request carries, § Running it, § Keeping it in sync; 10-CI-pipeline.md § Backend workflow (Integration job)
# paths: tools/postman/generate.py, api/postman/, Makefile, .github/workflows/backend.yml
# done: How to try it: not visible in the app. Run it as described in its paths (tools/postman/generate.py) and check the first scenario: "The generator reproduces the committed collection"; the CI job or the compose stack shows the result.
@task:P0-CI-04 @phase:0 @module:ci @feature:platform @area:infra @size:M
@depends:P0-CI-02,P0-DEV-01
@skills:contract-first-api,task-bundle-workflow
Feature: Add the Postman generator and the integration job wiring
  As an engineer
  I want "make postman" to regenerate the collection from the contract and CI to run it with Newman
  So that the 87 requests never drift from the 87 operations

  @positive
  Scenario: The generator reproduces the committed collection
    When I run "make postman"
    Then "api/postman/copilot.postman_collection.json" has 87 requests in 19 folders
    And "git diff --exit-code api/postman" is clean

  @negative
  Scenario: A contract change without regeneration fails CI
    Given a new operation is added to "api/openapi.yaml" and the collection is not regenerated
    When the contract job runs
    Then it fails because the committed collection differs from the regenerated one

  @affected
  Scenario: Secret variables stay marked secret
    When I read the three environment files
    Then "csrfToken", "agentToken" and "providerKey" are marked secret
    And there is no production environment file
