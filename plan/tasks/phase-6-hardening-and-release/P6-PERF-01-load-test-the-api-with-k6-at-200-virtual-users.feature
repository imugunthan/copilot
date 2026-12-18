# docs: 03-TDD.md § Non-functional targets; 07a-Best-practices-backend.md § Performance targets; 16-Test-strategy.md § Performance
# paths: tests/load/k6/, tests/load/README.md, .github/workflows/load.yml
# done: How to try it: run the suite yourself: tests/load/k6/ (journeys: npx playwright test tests/load/k6/ against the compose stack). It must pass for the phase gate.
@task:P6-PERF-01 @phase:6 @module:performance @feature:meet-performance-targets @area:test @size:M
@depends:P5-TRACE-01,P5-CR-04,P4-TASK-06 @nfr:NFR-07
@skills:task-bundle-workflow,fastapi-endpoint
Feature: Load-test the API with k6 at 200 virtual users
  As a tech lead
  I want a k6 script that runs the main read and write endpoints with 200 virtual users
  So that we know p95 reads are under 300 ms and writes under 500 ms before release

  @positive
  Scenario: Reads stay under 300 ms at p95 and writes under 500 ms
    Given the staging stack with the Trackonomy seed
    When k6 runs 200 virtual users for 10 minutes on overview, requirements, tasks and trace
    Then p95 reads are under 300 ms and p95 writes are under 500 ms

  @negative
  Scenario: A missed target fails the run with the endpoint
    Given "GET /v1/projects/{id}/trace" has p95 410 ms
    When the run ends
    Then it exits non-zero naming the endpoint and the value

  @affected
  Scenario: Query counts are asserted on the main list endpoints
    When the endpoint tests run
    Then each list endpoint passes its max-queries assertion
