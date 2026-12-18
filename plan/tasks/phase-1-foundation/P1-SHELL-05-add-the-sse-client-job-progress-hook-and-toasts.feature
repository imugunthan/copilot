# docs: sse-streaming-ui SKILL; 14-State-management.md § Live updates; 07-UX-references.md § Interaction rules (Long work); 05-Codebase-structure.md § Frontend (lib/sse.ts)
# paths: apps/web/src/lib/sse.ts, apps/web/src/features/jobs/, apps/web/src/stores/toasts.ts, apps/web/src/components/Toast.tsx
# done: How to try it: open the web app on the compose stack, then do the first scenario by hand: "Progress events update the item and done raises a toast". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/jobs/.
@task:P1-SHELL-05 @phase:1 @module:web-shell @feature:platform @area:frontend @size:M
@depends:P1-SHELL-02,P1-JOB-03 @nfr:NFR-07
@skills:sse-streaming-ui,tanstack-query-hooks,vitest-rtl-cases
Feature: Add the SSE client, job progress hook and toasts
  As a product owner
  I want long jobs to show a live dot, progress and a toast with a link when they finish
  So that I can keep working while generation and indexing run

  @positive
  Scenario: Progress events update the item and done raises a toast
    Given a job stream sends progress 40 "Generating TDD, section 3 of 7" then done
    When useJobProgress is mounted
    Then the item shows a live dot and 40 percent
    And a toast with a link to the result appears on done

  @negative
  Scenario: A dropped connection reconnects with Last-Event-ID
    Given the stream drops after event 12
    When the hook reconnects
    Then the request carries "Last-Event-ID: 12"

  @negative
  Scenario: An error event shows the problem title
    When the stream sends an "error" event
    Then a toast shows the title and the live dot stops

  @affected
  Scenario: Done invalidates the keys the job kind affects
    Given the job kind is "generate_artifacts"
    When done arrives
    Then the "artifacts" and "overview" queries are invalidated
