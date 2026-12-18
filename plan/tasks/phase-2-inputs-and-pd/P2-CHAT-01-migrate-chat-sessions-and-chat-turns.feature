# docs: 03-Tables-and-fields.md § Sessions and decisions (chat_sessions, chat_turns); schema.sql (chat_sessions_tenant, chat_turns_tenant)
# paths: apps/api/migrations/versions/0008_chat.py, apps/api/app/models/chat.py, apps/api/tests/unit/models/test_chat.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check chat_sessions,chat_turns with psql (\d) and run pytest apps/api/tests/unit/models/test_chat.py.
@task:P2-CHAT-01 @phase:2 @module:chat @feature:answer-open-questions @area:data @size:S
@depends:P2-SKL-01,P1-PROJ-01
@table:chat_sessions,chat_turns @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate chat_sessions and chat_turns
  As a tech lead
  I want the session and turn tables with one open session per project and document type
  So that clarification chats and later decision sessions are stored turn by turn

  @positive
  Scenario: A session records its skill version and model
    When a "pd_clarification" session is inserted with skill "pd-discovery" v3 and model "claude-opus-5-5"
    Then the row is stored with status "open"

  @negative
  Scenario: A second open session for the same document type is rejected
    Given an open "spec_pack" session for "tdd"
    When another open session for "tdd" is inserted
    Then the partial unique index fails

  @negative
  Scenario: A turn needs a role
    When a turn is inserted with role "system"
    Then the enum "turn_role" rejects it

  @affected
  Scenario: Deleting a session removes its turns only
    Given a session with 6 turns
    When the session row is deleted
    Then its 6 turns are deleted and other sessions are untouched
