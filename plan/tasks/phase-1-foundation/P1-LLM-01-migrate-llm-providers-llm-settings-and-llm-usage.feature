# docs: 03-Tables-and-fields.md § Admin (llm_providers, llm_settings, llm_usage); schema.sql (llm_provider enum)
# paths: apps/api/migrations/versions/0006_llm.py, apps/api/app/models/llm.py, apps/api/tests/unit/models/test_llm_tables.py
# done: How to try it: not visible in the app. Run alembic upgrade head, then alembic downgrade -1 and upgrade head again; check llm_providers,llm_settings,llm_usage with psql (\d) and run pytest apps/api/tests/unit/models/test_llm_tables.py.
@task:P1-LLM-01 @phase:1 @module:llm @feature:configure-llm-providers @area:data @size:M
@depends:P1-PROJ-01 @nfr:NFR-02
@table:llm_providers,llm_settings,llm_usage @skills:sqlalchemy-model-and-migration,rls-and-tenancy,pytest-cases
Feature: Migrate llm_providers, llm_settings and llm_usage
  As a tech lead
  I want the provider key, model setting and usage tables with their constraints
  So that keys are stored only as ciphertext plus last four characters and usage is metered per day

  @positive
  Scenario: The three tables and the provider enum exist
    When I run "alembic upgrade head"
    Then "llm_provider" lists "anthropic", "openai", "azure_openai" and "google"
    And "llm_providers" has "key_ciphertext" and "key_last4" but no plain key column

  @negative
  Scenario: A second key for the same provider in a workspace is rejected
    Given "Reckonsys" has an "anthropic" key ending "a91F"
    When another "anthropic" row is inserted
    Then the unique (workspace_id, provider) constraint fails

  @negative
  Scenario: An unknown task type is rejected
    When llm_settings gets the task_type "summaries"
    Then the CHECK against chat, long_document, vision, code_analysis and embeddings fails

  @affected
  Scenario: Daily usage rows are unique per project, provider, model and day
    Given a usage row for "Trackonomy staffing", "anthropic", "claude-opus-5-5" and today
    When the same combination is inserted again
    Then the unique constraint fails, so the gateway must upsert
