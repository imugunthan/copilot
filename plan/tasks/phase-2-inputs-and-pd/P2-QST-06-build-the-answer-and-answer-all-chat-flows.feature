# docs: 02-PRD.md § Sources (item 4), AC-02; 10-Screen-summaries.md § 03 · Sources; ux-screens/states/03a-Sources-answer-question-chat.png, 03b-Sources-answer-all-chat.png
# paths: apps/web/src/features/questions/useAnswerFlow.ts, apps/web/src/features/questions/AnswerDrawer.tsx
# done: How to try it: open /p/<project>/sources in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Answer one question in the drawer". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/features/questions/useAnswerFlow.ts.
# note: Uses MSW handlers until P2-CHAT-04 (stream) is merged.
@task:P2-QST-06 @phase:2 @module:questions @feature:answer-open-questions @area:frontend @size:M
@depends:P2-QST-05,P2-CHAT-06 @req:SRC-06 @ac:AC-02 @nfr:NFR-11
@screen:03-Sources @skills:react-feature-module,tanstack-query-hooks,sse-streaming-ui,midnight-ui,vitest-rtl-cases
Feature: Build the Answer and Answer all chat flows
  As a product owner
  I want to answer one question, or all seven in order, with buttons or free text in the chat drawer
  So that each answer is saved at once and the rest can be deferred

  Background:
    Given I am the product owner of "Trackonomy staffing" with 7 open questions

  @positive
  Scenario: Answer one question in the drawer
    When I choose "Answer" on "Q-04"
    Then the drawer "Answer Q-04" opens with "Staffing_policy.docx · §4", the skill "pd-discovery v3" and the model
    And I see the options "External ATS through its API", "Internal HR portal", "Email to the recruitment team" and "Defer · keep as unknown"
    When I choose "External ATS through its API"
    Then "Q-04" shows as answered and the open count drops to 6

  @positive
  Scenario: AC-02: Answer all walks the seven questions in order
    When I choose "Answer all (7)"
    Then the drawer shows "Question 1 of 7" with "Who approves an escalation to recruitment before it is sent?"
    When I answer 5 and choose "Defer the rest"
    Then 5 questions are Answered and 2 are Deferred with reasons

  @negative
  Scenario: A dropped stream keeps the draft answer
    Given the stream drops while the assistant replies
    When I retry
    Then my typed answer is still in the field

  @negative
  Scenario: Option buttons are disabled while a turn is sending
    When I send an answer
    Then the option buttons are disabled and the free-text box stays available

  @affected
  Scenario: The question list and Overview refresh after each answer
    When I answer "Q-01"
    Then the list and the Overview open-items count update without a reload

  @a11y
  Scenario: The drawer traps focus and returns it
    When I press Escape in the drawer
    Then it closes and focus returns to the trigger
