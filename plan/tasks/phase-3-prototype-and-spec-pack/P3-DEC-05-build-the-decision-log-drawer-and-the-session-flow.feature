# docs: 10-Screen-summaries.md § 07 · Spec Pack; 02-PRD.md § Spec Pack; ux-screens/states/07a-*.png, 07b-*.png
# paths: apps/web/src/features/spec-pack/DecisionSession.tsx, apps/web/src/features/spec-pack/DecisionList.tsx
# done: How to try it: open /p/<project>/spec-pack in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Open a session and choose an option". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/spec-pack/DecisionSession.tsx.
@task:P3-DEC-05 @phase:3 @module:decisions @feature:spec-pack-sessions @area:frontend @size:M
@depends:P3-DEC-03,P3-SPEC-06,P2-CHAT-06 @req:SP-01,SP-02 @ac:AC-08 @nfr:NFR-11
@screen:07-Spec-Pack @skills:react-feature-module,tanstack-query-hooks,midnight-ui,vitest-rtl-cases,sse-streaming-ui
Feature: Build the decision log drawer and the session flow
  As a tech lead
  I want to open a decision session for one document and see its decisions with options
  So that I can decide each item and see what still blocks Generate

  Background:
    Given I am the tech lead of "Trackonomy staffing"

  @positive
  Scenario: Open a session and choose an option
    When I choose "Start session" on the TDD card
    Then the drawer shows "D-004" with options and a recommendation
    When I choose "Celery and Redis"
    Then the decision shows as decided with my reason and the blocking count drops

  @negative
  Scenario: A failed stream keeps my chosen option
    Given the stream fails after I chose an option
    When I retry
    Then the option is still chosen

  @negative
  Scenario: Close session is disabled while a blocking decision is open
    Given 2 blocking decisions are open
    When I look at "Close session"
    Then it is disabled and names "D-004" and "D-005"

  @affected
  Scenario: The card shows the new count and enables Generate when none block
    When the last blocking decision is decided and the session is closed
    Then the TDD card shows "Generate" enabled

  @a11y
  Scenario: The drawer is keyboard operable
    When I tab through options and press Escape
    Then focus returns to the card button
