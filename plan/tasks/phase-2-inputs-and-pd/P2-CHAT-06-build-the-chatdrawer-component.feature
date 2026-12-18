# docs: 07-UX-references.md § Product components to build (Chat drawer), § Interaction rules; sse-streaming-ui SKILL; ux-screens/states/03a-Sources-answer-question-chat.png, 04a-PD-clarification-chat.png
# paths: apps/web/src/components/ChatDrawer.tsx, apps/web/src/components/__examples__/ChatDrawer.tsx, apps/web/src/stores/ui.ts
# done: How to try it: open /p/<project>/sources in the web app on the compose stack (dev server, seeded Trackonomy staffing project), then do the first scenario by hand: "Streamed tokens build the assistant message then commit on done". Real data needs its backend task merged; until then it shows mock data. Tests: npm run test -- apps/web/src/components/ChatDrawer.tsx.
# note: Shared by Sources, Product definition and Spec Pack sessions. Develop against MSW SSE handlers.
@task:P2-CHAT-06 @phase:2 @module:chat @feature:answer-open-questions @area:frontend @size:M
@depends:P1-SHELL-05,P2-CHAT-04 @nfr:NFR-11
@screen:03-Sources @skills:react-feature-module,sse-streaming-ui,midnight-ui,vitest-rtl-cases
Feature: Build the ChatDrawer component
  As a product owner
  I want a right-side drawer that streams assistant turns and shows options as buttons
  So that all chats in the product look and behave the same

  @positive
  Scenario: Streamed tokens build the assistant message then commit on done
    Given the stream sends tokens "Q-04: Which recruitment system" and "receives the escalation request?" then done
    When the drawer is open
    Then the message grows as tokens arrive and is stored in the session cache on done

  @positive
  Scenario: The header shows skill, model and source count
    When the drawer opens for "Answer Q-04"
    Then I see "Skill · pd-discovery v3", "Claude Opus 5.5" and the source count

  @negative
  Scenario: An error event shows the problem and keeps my draft
    When the stream sends an error event
    Then a toast shows the title and my typed reply is still in the field

  @negative
  Scenario: Option buttons disable while a turn sends
    When I click an option
    Then all options are disabled until done

  @affected
  Scenario: Closing the drawer updates the lists behind it
    When I close the drawer after answering
    Then the questions and overview queries are invalidated

  @a11y
  Scenario: The drawer is keyboard operable and respects reduced motion
    When I tab through options, press Escape and enable reduced motion
    Then focus is trapped, returns to the trigger and the typing animation is off
