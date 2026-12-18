# docs: 10-CI-pipeline.md § Backend workflow, § Required checks for merging, § Targets; 07a-Best-practices-backend.md § Testing
# paths: .github/workflows/backend.yml, apps/api/app/tools/check_rls.py, apps/api/tests/unit/tools/test_check_rls.py
# done: How to try it: not visible in the app. Run it as described in its paths (.github/workflows/backend.yml) and check the first scenario: "check_rls passes when every tenant table has a policy"; the CI job or the compose stack shows the result.
@task:P0-CI-01 @phase:0 @module:ci @feature:platform @area:infra @size:M
@depends:P0-REPO-03,P0-DEV-03 @nfr:NFR-01
@skills:task-bundle-workflow,rls-and-tenancy
Feature: Make the backend workflow green on the empty app
  As a tech lead
  I want the backend workflow to run lint, unit, migrations and security jobs and the check_rls tool
  So that no backend change can merge with a failing gate

  @positive
  Scenario: check_rls passes when every tenant table has a policy
    Given a database where every table with "workspace_id" has FORCE ROW LEVEL SECURITY and a policy
    When I run "python -m app.tools.check_rls"
    Then it exits 0

  @negative
  Scenario: check_rls fails for a table without a policy
    Given a table "widgets" with "workspace_id" and no policy
    When I run "python -m app.tools.check_rls"
    Then it exits non-zero and prints "widgets"

  @negative
  Scenario: Changed lines under 80% fail the unit job
    Given a pull request whose changed lines are 70% covered
    When the "unit" job runs "diff-cover --fail-under=80"
    Then the job fails

  @affected
  Scenario: Backend jobs run only when backend paths change
    Given a pull request that changes only "apps/web/src/main.tsx"
    When the workflows are evaluated
    Then the "backend" workflow does not run
    And the "frontend" workflow runs
