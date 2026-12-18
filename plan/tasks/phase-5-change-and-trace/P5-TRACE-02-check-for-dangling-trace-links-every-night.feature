# docs: 03-TDD.md § Background jobs (Nightly dangling-link check); 03-Tables-and-fields.md (trace_links.stale)
# paths: apps/api/app/worker/tasks/dangling_links.py, apps/api/tests/unit/trace/test_dangling.py
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/trace/test_dangling.py and read the first scenario: "A link to a removed source is marked stale". Its effect shows in the tasks that build on it.
@task:P5-TRACE-02 @phase:5 @module:traceability @feature:traceability @area:backend @size:S
@depends:P5-TRACE-01,P1-JOB-03 @req:TR-02 @nfr:NFR-06
@skills:celery-job,rls-and-tenancy,pytest-cases
Feature: Check for dangling trace links every night
  As a tech lead
  I want a nightly job that finds links to removed or stale items
  So that the matrix does not silently show links that no longer hold

  @positive
  Scenario: A link to a removed source is marked stale
    Given "Staffing_policy.docx" is removed
    When the nightly job runs
    Then links from its chunks are "stale"

  @negative
  Scenario: A clean project produces no changes and no alert
    Given every link is valid
    When the job runs
    Then no row changes

  @affected
  Scenario: Stale links appear as open items on the Overview
    When the job marks 3 links stale
    Then the Overview lists them as an open item
