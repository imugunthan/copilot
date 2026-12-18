# docs: 03-Tables-and-fields.md § Platform (jobs); 03-TDD.md § Background jobs
# paths: apps/api/migrations/versions/0004_jobs.py, apps/api/app/models/job.py, apps/api/tests/unit/models/test_jobs.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check jobs with psql (\d) and run pytest apps/api/tests/unit/models/test_jobs.py.
@task:P1-JOB-01 @phase:1 @module:jobs @feature:platform @area:data @size:S
@depends:P1-PROJ-01 @nfr:NFR-09
@table:jobs @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate the jobs table
  As a tech lead
  I want the jobs table with a partial unique index on queued and running work
  So that every long job is idempotent and its progress can be read

  @positive
  Scenario: The table accepts a queued job
    When a job of kind "generate_document" is inserted for "Trackonomy staffing"
    Then its status is "queued", progress 0 and attempts 0

  @negative
  Scenario: A second running job with the same input hash is rejected
    Given a "running" job with input hash "7f9e2c4a" for the project
    When another "queued" job with the same kind and hash is inserted
    Then the unique partial index fails

  @negative
  Scenario: Progress outside 0 to 100 is rejected
    When a job row is updated to progress 120
    Then the CHECK constraint fails

  @affected
  Scenario: A finished job frees its idempotency slot
    Given a "succeeded" job with input hash "7f9e2c4a"
    When a new job with the same hash is inserted
    Then the insert succeeds
