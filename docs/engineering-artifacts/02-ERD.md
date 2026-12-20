# Engineering Co-Pilot · ERD

Artifact 02 of 17 · backend · Dec 18, 2026

The entity-relationship diagram covers all 32 tables, split into four views so each stays readable. Keys and types match [03 Tables and fields](03-Tables-and-fields.md) and `repo/db/schema.sql`. Every entity except WORKSPACES and USERS also has `workspace_id`; it is left out of the diagrams to keep them readable.

## 1. Tenancy, projects and admin

```mermaid
erDiagram
  WORKSPACES ||--o{ MEMBERSHIPS : has
  USERS ||--o{ MEMBERSHIPS : joins
  WORKSPACES ||--o{ PROJECTS : contains
  PROJECTS ||--o{ PROJECT_MEMBERS : staffed_by
  USERS ||--o{ PROJECT_MEMBERS : is
  WORKSPACES ||--o{ SKILLS : owns
  SKILLS ||--o{ SKILL_VERSIONS : versions
  WORKSPACES ||--o{ LLM_PROVIDERS : configures
  WORKSPACES ||--o{ LLM_SETTINGS : sets
  WORKSPACES ||--o{ LLM_USAGE : meters
  PROJECTS ||--o{ AGENT_TOKENS : issues
  WORKSPACES ||--o{ AUDIT_EVENTS : logs
  PROJECTS ||--o{ JOBS : runs
  WORKSPACES {
    uuid id PK
    text slug UK
    text name
    text plan
    text data_region
    bytea data_key_ciphertext
    numeric_10_2 monthly_budget_usd
    smallint keep_prompts_days
    boolean redact_personal_names
    boolean agents_read_repository
    timestamptz created_at
    timestamptz updated_at
  }
  USERS {
    uuid id PK
    citext email UK
    text name
    text auth_provider
    text auth_subject
    text avatar_url
    timestamptz last_seen_at
    timestamptz created_at
  }
  MEMBERSHIPS {
    uuid id PK
    uuid user_id FK
    workspace_role role
    timestamptz created_at
  }
  PROJECTS {
    uuid id PK
    text name
    text client
    project_stage stage
    uuid product_owner_id FK
    uuid tech_lead_id FK
    timestamptz created_at
    timestamptz updated_at
  }
  PROJECT_MEMBERS {
    uuid id PK
    uuid project_id FK
    uuid user_id FK
    project_role role
    timestamptz created_at
  }
  SKILLS {
    uuid id PK
    text name
    text template_type
    uuid active_version_id FK
    timestamptz created_at
  }
  SKILL_VERSIONS {
    uuid id PK
    uuid skill_id FK
    integer number
    text instructions_md
    jsonb required_questions
    text output_template_md
    text output_format
    jsonb checks
    text model
    numeric_3_2 temperature
    text ask_when
    skill_status status
    uuid saved_by FK
    text note
    timestamptz created_at
  }
  LLM_PROVIDERS {
    uuid id PK
    llm_provider provider
    bytea key_ciphertext
    char_4 key_last4
    jsonb config
    boolean last_test_passed
    timestamptz last_test_at
    uuid added_by FK
    timestamptz created_at
  }
  LLM_SETTINGS {
    text task_type
    llm_provider provider
    text model
    llm_provider fallback_provider
    text fallback_model
  }
  LLM_USAGE {
    uuid id PK
    uuid project_id FK
    llm_provider provider
    text model
    date day
    bigint tokens_in
    bigint tokens_out
    numeric_12_4 cost_usd
  }
  AGENT_TOKENS {
    uuid id PK
    uuid project_id FK
    text name
    text token_hash UK
    text_array scopes
    timestamptz expires_at
    timestamptz last_used_at
    timestamptz revoked_at
    uuid created_by FK
    timestamptz created_at
  }
  AUDIT_EVENTS {
    uuid id PK
    text actor_type
    text actor_id
    text action
    text target
    jsonb metadata
    timestamptz at
  }
  JOBS {
    uuid id PK
    uuid project_id FK
    text kind
    text input_hash
    job_status status
    smallint progress
    text step
    text result_ref
    text error
    smallint attempts
    timestamptz created_at
    timestamptz finished_at
  }
```

## 2. Sources, questions and sessions

```mermaid
erDiagram
  PROJECTS ||--o{ SOURCES : ingests
  SOURCES ||--o{ SOURCE_CHUNKS : split_into
  PROJECTS ||--o{ QUESTIONS : raises
  SOURCE_CHUNKS |o--o{ QUESTIONS : cited_by
  CHAT_TURNS |o--o{ QUESTIONS : answers
  PROJECTS ||--o{ CHAT_SESSIONS : runs
  SKILL_VERSIONS ||--o{ CHAT_SESSIONS : drives
  CHAT_SESSIONS ||--o{ CHAT_TURNS : holds
  CHAT_SESSIONS ||--o{ DECISIONS : records
  PROJECTS {
    uuid id PK
    text name
    project_stage stage
  }
  SOURCES {
    uuid id PK
    uuid project_id FK
    source_kind kind
    text name
    text storage_key
    bigint size_bytes
    text repo_url
    text repo_branch
    index_status status
    integer items_extracted
    text error
    uuid added_by FK
    timestamptz removed_at
    timestamptz created_at
  }
  SOURCE_CHUNKS {
    uuid id PK
    uuid source_id FK
    integer ordinal
    text locator
    text text
    integer tokens
    vector_1536 embedding
    tsvector tsv
    timestamptz created_at
  }
  QUESTIONS {
    uuid id PK
    uuid project_id FK
    text code
    text text
    text area
    uuid source_chunk_id FK
    question_status status
    text answer
    uuid answer_turn_id FK
    text defer_reason
    text blocks_slice
    timestamptz created_at
    timestamptz updated_at
  }
  CHAT_SESSIONS {
    uuid id PK
    uuid project_id FK
    session_kind kind
    document_type document_type
    session_status status
    uuid skill_version_id FK
    text model
    uuid started_by FK
    timestamptz created_at
    timestamptz closed_at
  }
  CHAT_TURNS {
    uuid id PK
    uuid session_id FK
    turn_role role
    text content
    jsonb options
    integer tokens_in
    integer tokens_out
    timestamptz created_at
  }
  DECISIONS {
    uuid id PK
    uuid session_id FK
    text code
    text question
    jsonb options
    text choice
    text reason
    decision_status status
    boolean blocking
    uuid owner_id FK
    timestamptz created_at
    timestamptz decided_at
  }
  SKILL_VERSIONS {
    uuid id PK
    integer number
    text model
  }
```

## 3. Documents, prototype and traceability

```mermaid
erDiagram
  PROJECTS ||--o{ REQUIREMENTS : registers
  PROJECTS ||--o{ DOCUMENTS : has
  DOCUMENTS ||--o{ DOCUMENT_VERSIONS : versions
  DOCUMENT_VERSIONS ||--o{ REQUIREMENTS : introduces
  PROJECTS ||--o{ SPEC_PACK_REVISIONS : snapshots
  SPEC_PACK_REVISIONS |o--o{ DOCUMENT_VERSIONS : bundles
  PROJECTS ||--o{ PROTOTYPES : links
  PROTOTYPES |o--o{ SPEC_PACK_REVISIONS : informs
  PROJECTS ||--o{ TRACE_LINKS : connects
  PROJECTS {
    uuid id PK
    text name
    project_stage stage
  }
  REQUIREMENTS {
    uuid id PK
    uuid project_id FK
    text code
    text module
    text statement
    priority priority
    requirement_status status
    uuid owner_id FK
    uuid introduced_in FK
    timestamptz created_at
    timestamptz updated_at
  }
  DOCUMENTS {
    uuid id PK
    uuid project_id FK
    document_type type
    uuid current_version_id FK
    timestamptz created_at
  }
  DOCUMENT_VERSIONS {
    uuid id PK
    uuid document_id FK
    integer number
    text content_md
    version_status status
    uuid skill_version_id FK
    text model
    jsonb inputs
    jsonb checks
    uuid spec_pack_revision_id FK
    uuid approved_by FK
    timestamptz approved_at
    timestamptz created_at
  }
  SPEC_PACK_REVISIONS {
    uuid id PK
    uuid project_id FK
    integer number
    pack_status status
    uuid pd_version_id FK
    uuid prototype_id FK
    timestamptz published_at
    timestamptz created_at
  }
  PROTOTYPES {
    uuid id PK
    uuid project_id FK
    prototype_kind kind
    text url
    text storage_key
    integer version
    jsonb screens
    uuid uploaded_by FK
    timestamptz created_at
  }
  TRACE_LINKS {
    uuid id PK
    uuid project_id FK
    text from_type
    text from_id
    text to_type
    text to_id
    text kind
    text note
    boolean stale
    timestamptz created_at
  }
```

## 4. Engineering and change

```mermaid
erDiagram
  PROJECTS ||--o{ ARTIFACTS : has
  ARTIFACTS ||--o{ ARTIFACT_VERSIONS : versions
  SPEC_PACK_REVISIONS ||--o{ ARTIFACT_VERSIONS : source_of
  PROJECTS ||--o{ TASKS : plans
  SPEC_PACK_REVISIONS ||--o{ TASKS : scopes
  TASKS ||--o{ TASK_DEPENDENCIES : depends
  TASKS ||--o{ TASK_TESTS : verified_by
  PROJECTS ||--o{ CHANGE_REQUESTS : tracks
  DOCUMENT_VERSIONS ||--o{ CHANGE_REQUESTS : targets
  CHANGE_REQUESTS ||--o{ CR_IMPACTS : affects
  PROJECTS {
    uuid id PK
    text name
    project_stage stage
  }
  SPEC_PACK_REVISIONS {
    uuid id PK
    integer number
    pack_status status
  }
  ARTIFACTS {
    uuid id PK
    uuid project_id FK
    artifact_kind kind
    text file_name
    uuid current_version_id FK
    timestamptz created_at
  }
  ARTIFACT_VERSIONS {
    uuid id PK
    uuid artifact_id FK
    integer number
    uuid spec_pack_revision_id FK
    text format
    text content
    artifact_status status
    jsonb checks
    uuid skill_version_id FK
    timestamptz created_at
  }
  TASKS {
    uuid id PK
    uuid project_id FK
    text code
    text title
    text description
    text module
    text feature
    task_area area
    task_status status
    boolean rework
    jsonb builds_on
    text_array affects
    text_array definition_of_done
    uuid spec_pack_revision_id FK
    text commit_sha
    text pull_request_url
    timestamptz created_at
    timestamptz updated_at
  }
  TASK_DEPENDENCIES {
    uuid task_id FK
    uuid depends_on_id FK
  }
  TASK_TESTS {
    uuid id PK
    uuid task_id FK
    text code
    test_level level
    test_flow flow
    text title
    text given_text
    text when_text
    text then_text
    test_status status
    timestamptz last_run_at
  }
  CHANGE_REQUESTS {
    uuid id PK
    uuid project_id FK
    text code
    text title
    uuid target_version_id FK
    text section
    text change
    text reason
    cr_origin origin
    cr_status status
    uuid raised_by FK
    text decision_reason
    uuid decided_by FK
    timestamptz created_at
    timestamptz updated_at
  }
  CR_IMPACTS {
    uuid id PK
    uuid change_request_id FK
    text item_type
    text item_ref
    impact_effect effect
    text reason
  }
  DOCUMENT_VERSIONS {
    uuid id PK
    integer number
    version_status status
  }
```

## Relationship rules

- One-to-many is `||--o{`; an optional parent is `|o--o{`.
- Deleting a project cascades to everything under it; nothing cascades across projects.
- `task_dependencies` must stay acyclic; the task generator rejects a cycle and the API checks it on every change.
- `trace_links` is polymorphic (type and ID on both ends), so any traced item can point to any other; integrity is checked by a nightly job that flags dangling links.
