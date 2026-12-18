# docs: 01-OpenAPI-spec.md § Jobs, § Conventions (Long work), § Example; 14-State-management.md § Live updates; 03-TDD.md § Background jobs
# paths: apps/api/app/routers/jobs.py, apps/api/app/services/job_stream.py, apps/api/tests/unit/jobs/, apps/api/tests/integration/test_job_stream.py
# done: How to try it: on the compose stack, call getJob,streamJob from the OpenAPI docs page or the Postman collection with a seeded user's token and repeat the first scenario: "The stream emits progress then done". Not visible in the UI until its frontend task is done. Tests: pytest apps/api/tests/unit/jobs/.
@task:P1-JOB-03 @phase:1 @module:jobs @feature:platform @area:backend @size:M
@depends:P1-JOB-02,P1-AUTH-05 @nfr:NFR-07
@api:getJob,streamJob @skills:fastapi-endpoint,celery-job,contract-first-api,pytest-cases,rls-and-tenancy
Feature: Read a job and stream its progress over SSE
  As a product owner
  I want to follow a long job's progress without blocking the screen
  So that generation and indexing show Generating with live progress and a result link

  @positive
  Scenario: The stream emits progress then done
    Given a "generate_document" job is running
    When I open GET /v1/jobs/{jobId}/stream with Accept "text/event-stream"
    Then I receive "progress" events like {"progress":40,"step":"Generating TDD, section 3 of 7"}
    And a final "done" event with "resultRef" "document_version:..."

  @negative
  Scenario: A job of another workspace is a 404
    Given a job in "Acme"
    When a member of "Reckonsys" GETs /v1/jobs/{jobId}
    Then the status is 404

  @negative
  Scenario: An expired token closes the stream with 401
    When the access token expires during the stream
    Then the server ends the stream and the next call answers 401

  @affected
  Scenario: A failed job emits an error event the UI can show
    Given the job fails
    When I follow the stream
    Then an "error" event carries the problem title

  @integration
  Scenario: Follow a job end to end
    Given the worker runs a test job on the compose stack
    When I poll GET /v1/jobs/{jobId} and open the stream
    Then status moves queued, running, succeeded and the stream ends with "done"
