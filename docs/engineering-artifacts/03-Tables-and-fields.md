# Engineering Co-Pilot · Tables and fields

Artifact 03 of 17 · backend · Dec 18, 2026

The database has **32 tables and 29 enum types** in PostgreSQL 16 with pgvector. Every table except `workspaces` and `users` carries `workspace_id`, and row-level security filters on it. The full DDL is [`repo/db/schema.sql`](repo/db/schema.sql), generated from the same definition as this page and parse-checked with the PostgreSQL parser (pglast).

## Rules for every table

- **IDs:** `uuid` primary keys from `uuidv7()`, so IDs sort by creation time.
- **Tenancy:** `workspace_id uuid NOT NULL`; RLS policy `workspace_id = current_setting('app.workspace_id')::uuid`, set per connection by the API from the token. `FORCE ROW LEVEL SECURITY` applies it to the table owner too.
- **Time:** `timestamptz` everywhere, stored in UTC; the UI shows the user’s time zone.
- **Versions:** `document_versions`, `artifact_versions`, `skill_versions` and `audit_events` are append-only (an update trigger raises an error).
- **Soft delete:** only `sources.removed_at`; everything else uses status columns.
- **Human codes:** `code` columns (PD-REQ-014, TASK-211, CR-007, Q-04, D-004) are unique per project and never reused.
- **Migrations:** Alembic, one revision per change, with downgrade; a new table ships with its RLS policy in the same revision.

## Enum types

| Enum | Values |
| --- | --- |
| `workspace_role` | admin, member |
| `project_role` | product_owner, tech_lead, engineer, reviewer |
| `project_stage` | sources, product_definition, ux_prototype, spec_pack, engineering, validation |
| `source_kind` | document, transcript, image, repository |
| `index_status` | queued, indexing, ready, failed |
| `question_status` | open, answered, deferred |
| `session_kind` | pd_clarification, question_answering, spec_pack |
| `session_status` | open, closed |
| `turn_role` | user, assistant, tool |
| `decision_status` | open, decided, deferred |
| `document_type` | human_pd, ai_pd, prd, tdd, adr, product_ai_pipeline, agent_pipeline, ux_refs |
| `version_status` | draft, generated, in_review, approved, superseded, failed |
| `pack_status` | candidate, published, superseded |
| `priority` | must, should, could |
| `requirement_status` | draft, in_review, approved, deferred |
| `prototype_kind` | link, html |
| `artifact_kind` | openapi, erd, tables, sample_env, codebase_structure, branching, best_practices, agent_skills, integrations, ci_pipeline, docker, dependency_check, router, state_management, authentication, test_strategy, postman |
| `artifact_status` | generating, ready, failed |
| `task_status` | blocked, ready, with_agent, implemented, done |
| `task_area` | backend, frontend, data, integration, test |
| `test_level` | unit, integration |
| `test_flow` | positive, negative, affected |
| `test_status` | not_run, passing, failing |
| `cr_status` | submitted, assessing, approved, implementing, verified, closed, rejected, deferred |
| `cr_origin` | stakeholder, customer, ux_prototype, coding_agent, team |
| `impact_effect` | new, changed, unchanged |
| `llm_provider` | anthropic, openai, azure_openai, google |
| `job_status` | queued, running, succeeded, failed |
| `skill_status` | draft, active, superseded |

## Tenancy and people

### `workspaces`

One client organisation; the tenant boundary. Tenant root; a self policy limits reads to the current workspace.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `slug` | `text` | NOT NULL · UNIQUE · CHECK (slug ~ '^[a-z0-9-]{2,40}$') |  | Used in URLs: /w/<slug> |
| `name` | `text` | NOT NULL · CHECK (length(name) BETWEEN 1 AND 120) |  |  |
| `plan` | `text` | NOT NULL · CHECK (plan IN ('team','business','enterprise')) | `'team'` |  |
| `data_region` | `text` | NOT NULL · CHECK (data_region IN ('us','eu','in')) | `'us'` | Open question in PD |
| `data_key_ciphertext` | `bytea` | NOT NULL |  | Per-workspace data key, encrypted by KMS |
| `monthly_budget_usd` | `numeric(10,2)` | NULL · CHECK (monthly_budget_usd >= 0) |  |  |
| `keep_prompts_days` | `smallint` | NOT NULL · CHECK (keep_prompts_days IN (0,30,90)) | `90` |  |
| `redact_personal_names` | `boolean` | NOT NULL | `false` |  |
| `agents_read_repository` | `boolean` | NOT NULL | `true` |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

### `users`

A person; can belong to several workspaces. No RLS: read through memberships.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `email` | `citext` | NOT NULL · UNIQUE |  |  |
| `name` | `text` | NOT NULL |  |  |
| `auth_provider` | `text` | NOT NULL · CHECK (auth_provider IN ('google','microsoft','email')) |  |  |
| `auth_subject` | `text` | NULL |  | OIDC sub |
| `avatar_url` | `text` | NULL |  |  |
| `last_seen_at` | `timestamptz` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (auth_provider, auth_subject)`

### `memberships`

A user in a workspace with a workspace role. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `user_id` | `uuid` | FK → users.id · NOT NULL · ON DELETE CASCADE |  |  |
| `role` | `workspace_role` | NOT NULL | `'member'` |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (workspace_id, user_id)`

## Projects

### `projects`

A client engagement that goes through the six stages. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `name` | `text` | NOT NULL · CHECK (length(name) BETWEEN 1 AND 120) |  |  |
| `client` | `text` | NOT NULL |  |  |
| `stage` | `project_stage` | NOT NULL | `'sources'` |  |
| `product_owner_id` | `uuid` | FK → users.id · NOT NULL |  |  |
| `tech_lead_id` | `uuid` | FK → users.id · NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

**Keys, checks and indexes:** `UNIQUE (workspace_id, name)` · `INDEX (workspace_id, updated_at DESC)`

### `project_members`

A user’s role in one project. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `user_id` | `uuid` | FK → users.id · NOT NULL |  |  |
| `role` | `project_role` | NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (project_id, user_id)`

## Sources and questions

### `sources`

An uploaded file or a linked repository. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `kind` | `source_kind` | NOT NULL |  |  |
| `name` | `text` | NOT NULL |  | File name or repo name |
| `storage_key` | `text` | NULL |  | ws/<workspace_id>/sources/<id> |
| `size_bytes` | `bigint` | NULL · CHECK (size_bytes <= 104857600) |  | 100 MB limit |
| `repo_url` | `text` | NULL |  |  |
| `repo_branch` | `text` | NULL |  |  |
| `status` | `index_status` | NOT NULL | `'queued'` |  |
| `items_extracted` | `integer` | NOT NULL | `0` |  |
| `error` | `text` | NULL |  |  |
| `added_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `removed_at` | `timestamptz` | NULL |  | Soft delete; outputs marked stale |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `CHECK ((kind = 'repository') = (repo_url IS NOT NULL))` · `INDEX (project_id) WHERE removed_at IS NULL`

### `source_chunks`

A passage of a source, with its locator and embedding. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `source_id` | `uuid` | FK → sources.id · NOT NULL · ON DELETE CASCADE |  |  |
| `ordinal` | `integer` | NOT NULL |  | Order within the source |
| `locator` | `text` | NOT NULL |  | p.12 · 14:22 · src/app.py:40 |
| `text` | `text` | NOT NULL |  |  |
| `tokens` | `integer` | NOT NULL |  |  |
| `embedding` | `vector(1536)` | NULL |  | Dimension set by the workspace embedding model |
| `tsv` | `tsvector` | GENERATED ALWAYS AS (to_tsvector('english', text)) STORED |  | Full-text search |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (source_id, ordinal)` · `INDEX USING hnsw (embedding vector_cosine_ops)` · `INDEX USING gin (tsv)`

### `questions`

An open question or unknown raised from the sources. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | Q-01 |
| `text` | `text` | NOT NULL |  |  |
| `area` | `text` | NOT NULL |  |  |
| `source_chunk_id` | `uuid` | FK → source_chunks.id · NULL |  |  |
| `status` | `question_status` | NOT NULL | `'open'` |  |
| `answer` | `text` | NULL |  |  |
| `answer_turn_id` | `uuid` | FK → chat_turns.id · NULL |  |  |
| `defer_reason` | `text` | NULL |  |  |
| `blocks_slice` | `text` | NULL |  | Implementation slice it blocks |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

**Keys, checks and indexes:** `CHECK (status <> 'deferred' OR defer_reason IS NOT NULL)` · `UNIQUE (project_id, code)` · `INDEX (project_id, status)`

## Sessions and decisions

### `chat_sessions`

A clarification or decision chat. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `kind` | `session_kind` | NOT NULL |  |  |
| `document_type` | `document_type` | NULL |  | For spec_pack sessions |
| `status` | `session_status` | NOT NULL | `'open'` |  |
| `skill_version_id` | `uuid` | FK → skill_versions.id · NOT NULL |  |  |
| `model` | `text` | NOT NULL |  |  |
| `started_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `closed_at` | `timestamptz` | NULL |  |  |

**Keys, checks and indexes:** `UNIQUE (project_id, document_type) WHERE status = 'open'`

### `chat_turns`

One message in a session. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `session_id` | `uuid` | FK → chat_sessions.id · NOT NULL · ON DELETE CASCADE |  |  |
| `role` | `turn_role` | NOT NULL |  |  |
| `content` | `text` | NOT NULL |  |  |
| `options` | `jsonb` | NULL |  | Choices shown as buttons |
| `tokens_in` | `integer` | NULL |  |  |
| `tokens_out` | `integer` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `INDEX (session_id, created_at)`

### `decisions`

A decision proposed in a session and its outcome. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `session_id` | `uuid` | FK → chat_sessions.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | D-004 |
| `question` | `text` | NOT NULL |  |  |
| `options` | `jsonb` | NOT NULL · CHECK (jsonb_array_length(options) >= 2) |  |  |
| `choice` | `text` | NULL |  |  |
| `reason` | `text` | NULL |  |  |
| `status` | `decision_status` | NOT NULL | `'open'` |  |
| `blocking` | `boolean` | NOT NULL | `true` | Blocks generation while open |
| `owner_id` | `uuid` | FK → users.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `decided_at` | `timestamptz` | NULL |  |  |

**Keys, checks and indexes:** `CHECK (status <> 'decided' OR (choice IS NOT NULL AND reason IS NOT NULL))` · `INDEX (session_id, status)`

## Documents

### `requirements`

A requirement in the register. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | PD-REQ-014 |
| `module` | `text` | NOT NULL |  |  |
| `statement` | `text` | NOT NULL |  |  |
| `priority` | `priority` | NOT NULL |  |  |
| `status` | `requirement_status` | NOT NULL | `'draft'` |  |
| `owner_id` | `uuid` | FK → users.id · NULL |  |  |
| `introduced_in` | `uuid` | FK → document_versions.id · NOT NULL |  | Register version that added it |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

**Keys, checks and indexes:** `UNIQUE (project_id, code)` · `INDEX (project_id, module)`

### `documents`

One PD or Spec Pack document of a project. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `type` | `document_type` | NOT NULL |  |  |
| `current_version_id` | `uuid` | FK → document_versions.id · NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (project_id, type)`

### `document_versions`

An immutable version of a document. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `document_id` | `uuid` | FK → documents.id · NOT NULL · ON DELETE CASCADE |  |  |
| `number` | `integer` | NOT NULL · CHECK (number > 0) |  | Shown as r<number> |
| `content_md` | `text` | NOT NULL |  |  |
| `status` | `version_status` | NOT NULL | `'generated'` |  |
| `skill_version_id` | `uuid` | FK → skill_versions.id · NOT NULL |  |  |
| `model` | `text` | NOT NULL |  |  |
| `inputs` | `jsonb` | NOT NULL | `'{}'` | PD, prototype and decision versions used |
| `checks` | `jsonb` | NOT NULL | `'[]'` | Check results |
| `spec_pack_revision_id` | `uuid` | FK → spec_pack_revisions.id · NULL |  |  |
| `approved_by` | `uuid` | FK → users.id · NULL |  |  |
| `approved_at` | `timestamptz` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (document_id, number)`

### `spec_pack_revisions`

A coherent snapshot of the six Spec Pack documents. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `number` | `integer` | NOT NULL |  | r<number> |
| `status` | `pack_status` | NOT NULL | `'candidate'` |  |
| `pd_version_id` | `uuid` | FK → document_versions.id · NOT NULL |  |  |
| `prototype_id` | `uuid` | FK → prototypes.id · NULL |  |  |
| `published_at` | `timestamptz` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (project_id, number)`

### `trace_links`

A link between any two traced items. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `from_type` | `text` | NOT NULL |  | source_chunk, requirement, document_section, artifact, task, test |
| `from_id` | `text` | NOT NULL |  | UUID or code |
| `to_type` | `text` | NOT NULL |  |  |
| `to_id` | `text` | NOT NULL |  |  |
| `kind` | `text` | NOT NULL | `'derives'` | derives, verifies, not_applicable |
| `note` | `text` | NULL |  | Reason for not_applicable |
| `stale` | `boolean` | NOT NULL | `false` |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (from_type, from_id, to_type, to_id)` · `INDEX (project_id, to_type, to_id)`

## UX

### `prototypes`

A version of the linked or uploaded prototype. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `kind` | `prototype_kind` | NOT NULL |  |  |
| `url` | `text` | NULL |  |  |
| `storage_key` | `text` | NULL |  | Served from the sandbox domain |
| `version` | `integer` | NOT NULL |  | v<version> |
| `screens` | `jsonb` | NOT NULL | `'[]'` | UX codes and names |
| `uploaded_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `CHECK ((kind = 'link') = (url IS NOT NULL))` · `UNIQUE (project_id, version)`

## Engineering

### `artifacts`

One of the 17 engineering artifacts of a project. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `kind` | `artifact_kind` | NOT NULL |  |  |
| `file_name` | `text` | NOT NULL |  | api/openapi.yaml |
| `current_version_id` | `uuid` | FK → artifact_versions.id · NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (project_id, kind)`

### `artifact_versions`

An immutable version of an artifact. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `artifact_id` | `uuid` | FK → artifacts.id · NOT NULL · ON DELETE CASCADE |  |  |
| `number` | `integer` | NOT NULL |  |  |
| `spec_pack_revision_id` | `uuid` | FK → spec_pack_revisions.id · NOT NULL |  |  |
| `format` | `text` | NOT NULL |  | yaml, json, sql, mermaid, markdown, env, dockerfile |
| `content` | `text` | NOT NULL |  |  |
| `status` | `artifact_status` | NOT NULL | `'generating'` |  |
| `checks` | `jsonb` | NOT NULL | `'[]'` |  |
| `skill_version_id` | `uuid` | FK → skill_versions.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (artifact_id, number)`

### `tasks`

A unit of work for a coding agent. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | TASK-211 |
| `title` | `text` | NOT NULL |  |  |
| `description` | `text` | NOT NULL |  |  |
| `module` | `text` | NOT NULL |  |  |
| `feature` | `text` | NOT NULL |  |  |
| `area` | `task_area` | NOT NULL |  |  |
| `status` | `task_status` | NOT NULL | `'blocked'` |  |
| `rework` | `boolean` | NOT NULL | `false` | Set by an approved change request |
| `builds_on` | `jsonb` | NOT NULL | `'{}'` | api, tables, env |
| `affects` | `text[]` | NOT NULL | `'{}'` | Related modules |
| `definition_of_done` | `text[]` | NOT NULL | `'{}'` |  |
| `spec_pack_revision_id` | `uuid` | FK → spec_pack_revisions.id · NOT NULL |  |  |
| `commit_sha` | `text` | NULL |  | Reported by the agent |
| `pull_request_url` | `text` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

**Keys, checks and indexes:** `UNIQUE (project_id, code)` · `INDEX (project_id, status)`

### `task_dependencies`

Task A depends on task B. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `task_id` | `uuid` | FK → tasks.id · NOT NULL · ON DELETE CASCADE |  |  |
| `depends_on_id` | `uuid` | FK → tasks.id · NOT NULL · ON DELETE CASCADE |  |  |

**Keys, checks and indexes:** `PRIMARY KEY (task_id, depends_on_id)` · `CHECK (task_id <> depends_on_id)`

### `task_tests`

A unit or integration test case of a task. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `task_id` | `uuid` | FK → tasks.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | TEST-052 |
| `level` | `test_level` | NOT NULL |  |  |
| `flow` | `test_flow` | NULL |  | Unit tests only |
| `title` | `text` | NOT NULL |  |  |
| `given_text` | `text` | NOT NULL |  |  |
| `when_text` | `text` | NOT NULL |  |  |
| `then_text` | `text` | NOT NULL |  |  |
| `status` | `test_status` | NOT NULL | `'not_run'` |  |
| `last_run_at` | `timestamptz` | NULL |  |  |

**Keys, checks and indexes:** `CHECK ((level = 'unit') = (flow IS NOT NULL))` · `UNIQUE (task_id, code)`

## Change

### `change_requests`

A change to approved intent. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `code` | `text` | NOT NULL |  | CR-007 |
| `title` | `text` | NOT NULL |  |  |
| `target_version_id` | `uuid` | FK → document_versions.id · NOT NULL |  |  |
| `section` | `text` | NULL |  |  |
| `change` | `text` | NOT NULL |  |  |
| `reason` | `text` | NOT NULL |  |  |
| `origin` | `cr_origin` | NOT NULL |  |  |
| `status` | `cr_status` | NOT NULL | `'submitted'` |  |
| `raised_by` | `uuid` | FK → users.id · NULL |  | NULL when raised by a coding agent |
| `decision_reason` | `text` | NULL |  |  |
| `decided_by` | `uuid` | FK → users.id · NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `updated_at` | `timestamptz` | NOT NULL | `now()` | set by trigger |

**Keys, checks and indexes:** `UNIQUE (project_id, code)` · `INDEX (project_id, status)`

### `cr_impacts`

The effect of a change request on one item. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `change_request_id` | `uuid` | FK → change_requests.id · NOT NULL · ON DELETE CASCADE |  |  |
| `item_type` | `text` | NOT NULL |  | requirement, document, artifact, task, test |
| `item_ref` | `text` | NOT NULL |  | FR-031 |
| `effect` | `impact_effect` | NOT NULL |  |  |
| `reason` | `text` | NOT NULL |  |  |

**Keys, checks and indexes:** `UNIQUE (change_request_id, item_type, item_ref)`

## Admin

### `skills`

A skill bound to one document template. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `name` | `text` | NOT NULL · CHECK (name ~ '^[a-z0-9-]+$') |  | pd-discovery |
| `template_type` | `text` | NOT NULL |  |  |
| `active_version_id` | `uuid` | FK → skill_versions.id · NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (workspace_id, name)` · `UNIQUE (workspace_id, template_type)`

### `skill_versions`

An immutable version of a skill. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `skill_id` | `uuid` | FK → skills.id · NOT NULL · ON DELETE CASCADE |  |  |
| `number` | `integer` | NOT NULL |  | v<number> |
| `instructions_md` | `text` | NOT NULL |  | SKILL.md body |
| `required_questions` | `jsonb` | NOT NULL | `'[]'` |  |
| `output_template_md` | `text` | NOT NULL |  |  |
| `output_format` | `text` | NOT NULL · CHECK (output_format IN ('markdown','markdown_json','json')) |  |  |
| `checks` | `jsonb` | NOT NULL | `'[]'` |  |
| `model` | `text` | NULL |  | NULL uses the workspace default |
| `temperature` | `numeric(3,2)` | NOT NULL · CHECK (temperature BETWEEN 0 AND 1) | `0.2` |  |
| `ask_when` | `text` | NOT NULL · CHECK (ask_when IN ('before_writing','while_writing','never')) | `'before_writing'` |  |
| `status` | `skill_status` | NOT NULL | `'draft'` |  |
| `saved_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `note` | `text` | NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (skill_id, number)`

### `llm_providers`

An encrypted provider key and its settings. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `provider` | `llm_provider` | NOT NULL |  |  |
| `key_ciphertext` | `bytea` | NOT NULL |  | AES-256-GCM with the workspace data key |
| `key_last4` | `char(4)` | NOT NULL |  | Shown in the UI |
| `config` | `jsonb` | NOT NULL | `'{}'` | endpoint, deployment, project, region |
| `last_test_passed` | `boolean` | NULL |  |  |
| `last_test_at` | `timestamptz` | NULL |  |  |
| `added_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `UNIQUE (workspace_id, provider)`

### `llm_settings`

Default model per task type and the fallback. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `task_type` | `text` | NOT NULL · CHECK (task_type IN ('chat','long_document','vision','code_analysis','embeddings')) |  |  |
| `provider` | `llm_provider` | NOT NULL |  |  |
| `model` | `text` | NOT NULL |  |  |
| `fallback_provider` | `llm_provider` | NULL |  |  |
| `fallback_model` | `text` | NULL |  |  |

**Keys, checks and indexes:** `PRIMARY KEY (workspace_id, task_type)`

### `llm_usage`

Daily token use and cost per project and model. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NULL |  |  |
| `provider` | `llm_provider` | NOT NULL |  |  |
| `model` | `text` | NOT NULL |  |  |
| `day` | `date` | NOT NULL |  |  |
| `tokens_in` | `bigint` | NOT NULL | `0` |  |
| `tokens_out` | `bigint` | NOT NULL | `0` |  |
| `cost_usd` | `numeric(12,4)` | NOT NULL | `0` |  |

**Keys, checks and indexes:** `UNIQUE (workspace_id, project_id, provider, model, day)`

## Platform

### `jobs`

A background job and its progress. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NULL |  |  |
| `kind` | `text` | NOT NULL |  |  |
| `input_hash` | `text` | NOT NULL |  | Idempotency key |
| `status` | `job_status` | NOT NULL | `'queued'` |  |
| `progress` | `smallint` | NOT NULL · CHECK (progress BETWEEN 0 AND 100) | `0` |  |
| `step` | `text` | NULL |  |  |
| `result_ref` | `text` | NULL |  |  |
| `error` | `text` | NULL |  |  |
| `attempts` | `smallint` | NOT NULL | `0` |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |
| `finished_at` | `timestamptz` | NULL |  |  |

**Keys, checks and indexes:** `UNIQUE (project_id, kind, input_hash) WHERE status IN ('queued','running')` · `INDEX (workspace_id, created_at DESC)`

### `agent_tokens`

A project-scoped token for coding agents. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `project_id` | `uuid` | FK → projects.id · NOT NULL · ON DELETE CASCADE |  |  |
| `name` | `text` | NOT NULL |  |  |
| `token_hash` | `text` | NOT NULL · UNIQUE |  | SHA-256 |
| `scopes` | `text[]` | NOT NULL | `'{agent:read,agent:status}'` |  |
| `expires_at` | `timestamptz` | NOT NULL |  | At most 90 days |
| `last_used_at` | `timestamptz` | NULL |  |  |
| `revoked_at` | `timestamptz` | NULL |  |  |
| `created_by` | `uuid` | FK → users.id · NOT NULL |  |  |
| `created_at` | `timestamptz` | NOT NULL | `now()` |  |

### `audit_events`

Append-only audit log. Row-level security on `workspace_id`.

| Field | Type | Constraints | Default | Notes |
| --- | --- | --- | --- | --- |
| `id` | `uuid` | PK | `uuidv7()` |  |
| `workspace_id` | `uuid` | FK → workspaces.id · NOT NULL |  | RLS key |
| `actor_type` | `text` | NOT NULL · CHECK (actor_type IN ('user','agent','system')) |  |  |
| `actor_id` | `text` | NOT NULL |  |  |
| `action` | `text` | NOT NULL |  | document_version.approved |
| `target` | `text` | NOT NULL |  |  |
| `metadata` | `jsonb` | NOT NULL | `'{}'` |  |
| `at` | `timestamptz` | NOT NULL | `now()` |  |

**Keys, checks and indexes:** `INDEX (workspace_id, at DESC)`
