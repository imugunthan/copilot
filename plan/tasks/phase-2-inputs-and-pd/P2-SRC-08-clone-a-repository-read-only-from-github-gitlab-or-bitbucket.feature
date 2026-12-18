# docs: 09-Third-party-integrations.md § Contracts with each provider (Git providers), (GitHub, GitLab, Bitbucket rows); 04-Sample-env.md (Git providers row)
# paths: apps/api/app/integrations/git_github.py, apps/api/app/integrations/git_gitlab.py, apps/api/app/integrations/git_bitbucket.py, apps/api/app/ingest/repo_fetch.py, apps/api/tests/unit/integrations/, apps/api/tests/fixtures/repos/
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/integrations/ and read the first scenario: "A shallow single-branch clone is deleted after indexing". Its effect shows in the tasks that build on it.
@task:P2-SRC-08 @phase:2 @module:sources @feature:add-sources @area:backend @size:M
@depends:P2-SRC-04,P1-PLAT-06 @req:SRC-04 @nfr:NFR-02
@skills:celery-job,rls-and-tenancy,pytest-cases
Feature: Clone a repository read-only from GitHub, GitLab or Bitbucket
  As a tech lead
  I want the platform repository fetched with a shallow, read-only clone
  So that its structure, APIs and data model can be indexed without write access

  @positive
  Scenario: A shallow single-branch clone is deleted after indexing
    Given the local fixture repository "trackonomy/platform" on branch "main"
    When the repository is fetched
    Then the clone uses depth 1 and one branch
    And the clone directory is deleted after the index job

  @negative
  Scenario: Files that look like secrets are never read
    Given the repository contains ".env" and "id_rsa"
    When the file list is built
    Then those files are skipped and binary files are skipped

  @negative
  Scenario: A repository over 20,000 files fails with the limit
    Given a repository with 20,001 files
    When it is fetched
    Then the source is "failed" with "over the 20,000 file limit"

  @affected
  Scenario: A token for the Git host is stored encrypted
    When a GitLab token is saved for the source
    Then only ciphertext is stored and the token is never logged
