# docs: 06-Branching-strategy.md § Release; 10-CI-pipeline.md; .github/workflows/
# paths: .github/workflows/release.yml
# done: How to try it: not visible in the app. Run it as described in its paths (.github/workflows/release.yml) and check the first scenario: "A v1.0.0 tag waits for approval then deploys"; the CI job or the compose stack shows the result.
@task:P6-REL-03 @phase:6 @module:release @feature:release-v1 @area:infra @size:S
@depends:P6-REL-02,P6-OPS-01
@skills:task-bundle-workflow
Feature: Tag v1.0.0 with manual approval
  As a tech lead
  I want the release pipeline to deploy v1.0.0 to production after a manual approval
  So that nothing reaches production without a person agreeing

  @positive
  Scenario: A v1.0.0 tag waits for approval then deploys
    When I push the tag "v1.0.0"
    Then the pipeline builds, waits for approval and then deploys to production

  @negative
  Scenario: A failing smoke test rolls the release back
    Given the smoke test fails after deploy
    When the pipeline ends
    Then the previous version is restored

  @affected
  Scenario: Migrations run before the new version takes traffic
    When the deploy runs
    Then the Alembic upgrade finishes first and the old version keeps serving until then
