-- Engineering Co-Pilot · schema.sql (artifact 03)
-- PostgreSQL 16 + pgvector. Generated from the same definition as 03-Tables-and-fields.md.
-- Apply through Alembic; this file is the reviewed reference.

CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pg_uuidv7;  -- provides uuidv7() before PG 18

CREATE FUNCTION touch_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at := now(); RETURN NEW; END $$;

CREATE FUNCTION forbid_update() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION '% rows are append-only', TG_TABLE_NAME; END $$;

CREATE TYPE workspace_role AS ENUM ('admin', 'member');
CREATE TYPE project_role AS ENUM ('product_owner', 'tech_lead', 'engineer', 'reviewer');
CREATE TYPE project_stage AS ENUM ('sources', 'product_definition', 'ux_prototype', 'spec_pack', 'engineering', 'validation');
CREATE TYPE source_kind AS ENUM ('document', 'transcript', 'image', 'repository');
CREATE TYPE index_status AS ENUM ('queued', 'indexing', 'ready', 'failed');
CREATE TYPE question_status AS ENUM ('open', 'answered', 'deferred');
CREATE TYPE session_kind AS ENUM ('pd_clarification', 'question_answering', 'spec_pack');
CREATE TYPE session_status AS ENUM ('open', 'closed');
CREATE TYPE turn_role AS ENUM ('user', 'assistant', 'tool');
CREATE TYPE decision_status AS ENUM ('open', 'decided', 'deferred');
CREATE TYPE document_type AS ENUM ('human_pd', 'ai_pd', 'prd', 'tdd', 'adr', 'product_ai_pipeline', 'agent_pipeline', 'ux_refs');
CREATE TYPE version_status AS ENUM ('draft', 'generated', 'in_review', 'approved', 'superseded', 'failed');
CREATE TYPE pack_status AS ENUM ('candidate', 'published', 'superseded');
CREATE TYPE priority AS ENUM ('must', 'should', 'could');
CREATE TYPE requirement_status AS ENUM ('draft', 'in_review', 'approved', 'deferred');
CREATE TYPE prototype_kind AS ENUM ('link', 'html');
CREATE TYPE artifact_kind AS ENUM ('openapi', 'erd', 'tables', 'sample_env', 'codebase_structure', 'branching', 'best_practices', 'agent_skills', 'integrations', 'ci_pipeline', 'docker', 'dependency_check', 'router', 'state_management', 'authentication', 'test_strategy', 'postman');
CREATE TYPE artifact_status AS ENUM ('generating', 'ready', 'failed');
CREATE TYPE task_status AS ENUM ('blocked', 'ready', 'with_agent', 'implemented', 'done');
CREATE TYPE task_area AS ENUM ('backend', 'frontend', 'data', 'integration', 'test');
CREATE TYPE test_level AS ENUM ('unit', 'integration');
CREATE TYPE test_flow AS ENUM ('positive', 'negative', 'affected');
CREATE TYPE test_status AS ENUM ('not_run', 'passing', 'failing');
CREATE TYPE cr_status AS ENUM ('submitted', 'assessing', 'approved', 'implementing', 'verified', 'closed', 'rejected', 'deferred');
CREATE TYPE cr_origin AS ENUM ('stakeholder', 'customer', 'ux_prototype', 'coding_agent', 'team');
CREATE TYPE impact_effect AS ENUM ('new', 'changed', 'unchanged');
CREATE TYPE llm_provider AS ENUM ('anthropic', 'openai', 'azure_openai', 'google');
CREATE TYPE job_status AS ENUM ('queued', 'running', 'succeeded', 'failed');
CREATE TYPE skill_status AS ENUM ('draft', 'active', 'superseded');

CREATE TABLE workspaces (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  slug text NOT NULL UNIQUE CHECK (slug ~ '^[a-z0-9-]{2,40}$'),
  name text NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  plan text NOT NULL CHECK (plan IN ('team','business','enterprise')) DEFAULT 'team',
  data_region text NOT NULL CHECK (data_region IN ('us','eu','in')) DEFAULT 'us',
  data_key_ciphertext bytea NOT NULL,
  monthly_budget_usd numeric(10,2) NULL CHECK (monthly_budget_usd >= 0),
  keep_prompts_days smallint NOT NULL CHECK (keep_prompts_days IN (0,30,90)) DEFAULT 90,
  redact_personal_names boolean NOT NULL DEFAULT false,
  agents_read_repository boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TRIGGER workspaces_touch BEFORE UPDATE ON workspaces FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  email citext NOT NULL UNIQUE,
  name text NOT NULL,
  auth_provider text NOT NULL CHECK (auth_provider IN ('google','microsoft','email')),
  auth_subject text NULL,
  avatar_url text NULL,
  last_seen_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX users_auth_provider_auth_subject_uq ON users (auth_provider, auth_subject);

CREATE TABLE memberships (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  role workspace_role NOT NULL DEFAULT 'member',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX memberships_workspace_id_user_id_uq ON memberships (workspace_id, user_id);
ALTER TABLE memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE memberships FORCE ROW LEVEL SECURITY;
CREATE POLICY memberships_tenant ON memberships USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE projects (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  name text NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  client text NOT NULL,
  stage project_stage NOT NULL DEFAULT 'sources',
  product_owner_id uuid REFERENCES users(id) NOT NULL,
  tech_lead_id uuid REFERENCES users(id) NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX projects_workspace_id_name_uq ON projects (workspace_id, name);
CREATE INDEX projects_workspace_id_updated_at_ix ON projects (workspace_id, updated_at DESC);
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects FORCE ROW LEVEL SECURITY;
CREATE POLICY projects_tenant ON projects USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);
CREATE TRIGGER projects_touch BEFORE UPDATE ON projects FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE project_members (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  user_id uuid REFERENCES users(id) NOT NULL,
  role project_role NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX project_members_project_id_user_id_uq ON project_members (project_id, user_id);
ALTER TABLE project_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_members FORCE ROW LEVEL SECURITY;
CREATE POLICY project_members_tenant ON project_members USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE sources (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  kind source_kind NOT NULL,
  name text NOT NULL,
  storage_key text NULL,
  size_bytes bigint NULL CHECK (size_bytes <= 104857600),
  repo_url text NULL,
  repo_branch text NULL,
  status index_status NOT NULL DEFAULT 'queued',
  items_extracted integer NOT NULL DEFAULT 0,
  error text NULL,
  added_by uuid REFERENCES users(id) NOT NULL,
  removed_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((kind = 'repository') = (repo_url IS NOT NULL))
);
CREATE INDEX sources_project_id_ix ON sources (project_id) WHERE removed_at IS NULL;
ALTER TABLE sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE sources FORCE ROW LEVEL SECURITY;
CREATE POLICY sources_tenant ON sources USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE source_chunks (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  source_id uuid REFERENCES sources(id) ON DELETE CASCADE NOT NULL,
  ordinal integer NOT NULL,
  locator text NOT NULL,
  text text NOT NULL,
  tokens integer NOT NULL,
  embedding vector(1536) NULL,
  tsv tsvector GENERATED ALWAYS AS (to_tsvector('english', text)) STORED,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX source_chunks_source_id_ordinal_uq ON source_chunks (source_id, ordinal);
CREATE INDEX source_chunks_embedding_vector_cosine_ops_hnsw ON source_chunks USING hnsw (embedding vector_cosine_ops);
CREATE INDEX source_chunks_tsv_gin ON source_chunks USING gin (tsv);
ALTER TABLE source_chunks ENABLE ROW LEVEL SECURITY;
ALTER TABLE source_chunks FORCE ROW LEVEL SECURITY;
CREATE POLICY source_chunks_tenant ON source_chunks USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE skills (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  name text NOT NULL CHECK (name ~ '^[a-z0-9-]+$'),
  template_type text NOT NULL,
  active_version_id uuid NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX skills_workspace_id_name_uq ON skills (workspace_id, name);
CREATE UNIQUE INDEX skills_workspace_id_template_type_uq ON skills (workspace_id, template_type);
ALTER TABLE skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE skills FORCE ROW LEVEL SECURITY;
CREATE POLICY skills_tenant ON skills USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE skill_versions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  skill_id uuid REFERENCES skills(id) ON DELETE CASCADE NOT NULL,
  number integer NOT NULL,
  instructions_md text NOT NULL,
  required_questions jsonb NOT NULL DEFAULT '[]',
  output_template_md text NOT NULL,
  output_format text NOT NULL CHECK (output_format IN ('markdown','markdown_json','json')),
  checks jsonb NOT NULL DEFAULT '[]',
  model text NULL,
  temperature numeric(3,2) NOT NULL CHECK (temperature BETWEEN 0 AND 1) DEFAULT 0.2,
  ask_when text NOT NULL CHECK (ask_when IN ('before_writing','while_writing','never')) DEFAULT 'before_writing',
  status skill_status NOT NULL DEFAULT 'draft',
  saved_by uuid REFERENCES users(id) NOT NULL,
  note text NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX skill_versions_skill_id_number_uq ON skill_versions (skill_id, number);
ALTER TABLE skill_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE skill_versions FORCE ROW LEVEL SECURITY;
CREATE POLICY skill_versions_tenant ON skill_versions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE chat_sessions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  kind session_kind NOT NULL,
  document_type document_type NULL,
  status session_status NOT NULL DEFAULT 'open',
  skill_version_id uuid REFERENCES skill_versions(id) NOT NULL,
  model text NOT NULL,
  started_by uuid REFERENCES users(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz NULL
);
CREATE UNIQUE INDEX chat_sessions_project_id_document_type_uq ON chat_sessions (project_id, document_type) WHERE status = 'open';
ALTER TABLE chat_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_sessions FORCE ROW LEVEL SECURITY;
CREATE POLICY chat_sessions_tenant ON chat_sessions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE chat_turns (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  session_id uuid REFERENCES chat_sessions(id) ON DELETE CASCADE NOT NULL,
  role turn_role NOT NULL,
  content text NOT NULL,
  options jsonb NULL,
  tokens_in integer NULL,
  tokens_out integer NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX chat_turns_session_id_created_at_ix ON chat_turns (session_id, created_at);
ALTER TABLE chat_turns ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_turns FORCE ROW LEVEL SECURITY;
CREATE POLICY chat_turns_tenant ON chat_turns USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE questions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  text text NOT NULL,
  area text NOT NULL,
  source_chunk_id uuid REFERENCES source_chunks(id) NULL,
  status question_status NOT NULL DEFAULT 'open',
  answer text NULL,
  answer_turn_id uuid REFERENCES chat_turns(id) NULL,
  defer_reason text NULL,
  blocks_slice text NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (status <> 'deferred' OR defer_reason IS NOT NULL)
);
CREATE UNIQUE INDEX questions_project_id_code_uq ON questions (project_id, code);
CREATE INDEX questions_project_id_status_ix ON questions (project_id, status);
ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE questions FORCE ROW LEVEL SECURITY;
CREATE POLICY questions_tenant ON questions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);
CREATE TRIGGER questions_touch BEFORE UPDATE ON questions FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE decisions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  session_id uuid REFERENCES chat_sessions(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  question text NOT NULL,
  options jsonb NOT NULL CHECK (jsonb_array_length(options) >= 2),
  choice text NULL,
  reason text NULL,
  status decision_status NOT NULL DEFAULT 'open',
  blocking boolean NOT NULL DEFAULT true,
  owner_id uuid REFERENCES users(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  decided_at timestamptz NULL,
  CHECK (status <> 'decided' OR (choice IS NOT NULL AND reason IS NOT NULL))
);
CREATE INDEX decisions_session_id_status_ix ON decisions (session_id, status);
ALTER TABLE decisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE decisions FORCE ROW LEVEL SECURITY;
CREATE POLICY decisions_tenant ON decisions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE documents (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  type document_type NOT NULL,
  current_version_id uuid NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX documents_project_id_type_uq ON documents (project_id, type);
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents FORCE ROW LEVEL SECURITY;
CREATE POLICY documents_tenant ON documents USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE prototypes (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  kind prototype_kind NOT NULL,
  url text NULL,
  storage_key text NULL,
  version integer NOT NULL,
  screens jsonb NOT NULL DEFAULT '[]',
  uploaded_by uuid REFERENCES users(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((kind = 'link') = (url IS NOT NULL))
);
CREATE UNIQUE INDEX prototypes_project_id_version_uq ON prototypes (project_id, version);
ALTER TABLE prototypes ENABLE ROW LEVEL SECURITY;
ALTER TABLE prototypes FORCE ROW LEVEL SECURITY;
CREATE POLICY prototypes_tenant ON prototypes USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE spec_pack_revisions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  number integer NOT NULL,
  status pack_status NOT NULL DEFAULT 'candidate',
  pd_version_id uuid NOT NULL,
  prototype_id uuid REFERENCES prototypes(id) NULL,
  published_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX spec_pack_revisions_project_id_number_uq ON spec_pack_revisions (project_id, number);
ALTER TABLE spec_pack_revisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE spec_pack_revisions FORCE ROW LEVEL SECURITY;
CREATE POLICY spec_pack_revisions_tenant ON spec_pack_revisions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE document_versions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  document_id uuid REFERENCES documents(id) ON DELETE CASCADE NOT NULL,
  number integer NOT NULL CHECK (number > 0),
  content_md text NOT NULL,
  status version_status NOT NULL DEFAULT 'generated',
  skill_version_id uuid REFERENCES skill_versions(id) NOT NULL,
  model text NOT NULL,
  inputs jsonb NOT NULL DEFAULT '{}',
  checks jsonb NOT NULL DEFAULT '[]',
  spec_pack_revision_id uuid REFERENCES spec_pack_revisions(id) NULL,
  approved_by uuid REFERENCES users(id) NULL,
  approved_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX document_versions_document_id_number_uq ON document_versions (document_id, number);
ALTER TABLE document_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_versions FORCE ROW LEVEL SECURITY;
CREATE POLICY document_versions_tenant ON document_versions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE requirements (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  module text NOT NULL,
  statement text NOT NULL,
  priority priority NOT NULL,
  status requirement_status NOT NULL DEFAULT 'draft',
  owner_id uuid REFERENCES users(id) NULL,
  introduced_in uuid REFERENCES document_versions(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX requirements_project_id_code_uq ON requirements (project_id, code);
CREATE INDEX requirements_project_id_module_ix ON requirements (project_id, module);
ALTER TABLE requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE requirements FORCE ROW LEVEL SECURITY;
CREATE POLICY requirements_tenant ON requirements USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);
CREATE TRIGGER requirements_touch BEFORE UPDATE ON requirements FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE trace_links (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  from_type text NOT NULL,
  from_id text NOT NULL,
  to_type text NOT NULL,
  to_id text NOT NULL,
  kind text NOT NULL DEFAULT 'derives',
  note text NULL,
  stale boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX trace_links_from_type_from_id_to_type_to_id_uq ON trace_links (from_type, from_id, to_type, to_id);
CREATE INDEX trace_links_project_id_to_type_to_id_ix ON trace_links (project_id, to_type, to_id);
ALTER TABLE trace_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE trace_links FORCE ROW LEVEL SECURITY;
CREATE POLICY trace_links_tenant ON trace_links USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE artifacts (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  kind artifact_kind NOT NULL,
  file_name text NOT NULL,
  current_version_id uuid NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX artifacts_project_id_kind_uq ON artifacts (project_id, kind);
ALTER TABLE artifacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE artifacts FORCE ROW LEVEL SECURITY;
CREATE POLICY artifacts_tenant ON artifacts USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE artifact_versions (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  artifact_id uuid REFERENCES artifacts(id) ON DELETE CASCADE NOT NULL,
  number integer NOT NULL,
  spec_pack_revision_id uuid REFERENCES spec_pack_revisions(id) NOT NULL,
  format text NOT NULL,
  content text NOT NULL,
  status artifact_status NOT NULL DEFAULT 'generating',
  checks jsonb NOT NULL DEFAULT '[]',
  skill_version_id uuid REFERENCES skill_versions(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX artifact_versions_artifact_id_number_uq ON artifact_versions (artifact_id, number);
ALTER TABLE artifact_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE artifact_versions FORCE ROW LEVEL SECURITY;
CREATE POLICY artifact_versions_tenant ON artifact_versions USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE tasks (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  title text NOT NULL,
  description text NOT NULL,
  module text NOT NULL,
  feature text NOT NULL,
  area task_area NOT NULL,
  status task_status NOT NULL DEFAULT 'blocked',
  rework boolean NOT NULL DEFAULT false,
  builds_on jsonb NOT NULL DEFAULT '{}',
  affects text[] NOT NULL DEFAULT '{}',
  definition_of_done text[] NOT NULL DEFAULT '{}',
  spec_pack_revision_id uuid REFERENCES spec_pack_revisions(id) NOT NULL,
  commit_sha text NULL,
  pull_request_url text NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX tasks_project_id_code_uq ON tasks (project_id, code);
CREATE INDEX tasks_project_id_status_ix ON tasks (project_id, status);
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks FORCE ROW LEVEL SECURITY;
CREATE POLICY tasks_tenant ON tasks USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);
CREATE TRIGGER tasks_touch BEFORE UPDATE ON tasks FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE task_dependencies (
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  task_id uuid REFERENCES tasks(id) ON DELETE CASCADE NOT NULL,
  depends_on_id uuid REFERENCES tasks(id) ON DELETE CASCADE NOT NULL,
  PRIMARY KEY (task_id, depends_on_id),
  CHECK (task_id <> depends_on_id)
);
ALTER TABLE task_dependencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_dependencies FORCE ROW LEVEL SECURITY;
CREATE POLICY task_dependencies_tenant ON task_dependencies USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE task_tests (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  task_id uuid REFERENCES tasks(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  level test_level NOT NULL,
  flow test_flow NULL,
  title text NOT NULL,
  given_text text NOT NULL,
  when_text text NOT NULL,
  then_text text NOT NULL,
  status test_status NOT NULL DEFAULT 'not_run',
  last_run_at timestamptz NULL,
  CHECK ((level = 'unit') = (flow IS NOT NULL))
);
CREATE UNIQUE INDEX task_tests_task_id_code_uq ON task_tests (task_id, code);
ALTER TABLE task_tests ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_tests FORCE ROW LEVEL SECURITY;
CREATE POLICY task_tests_tenant ON task_tests USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE change_requests (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  code text NOT NULL,
  title text NOT NULL,
  target_version_id uuid REFERENCES document_versions(id) NOT NULL,
  section text NULL,
  change text NOT NULL,
  reason text NOT NULL,
  origin cr_origin NOT NULL,
  status cr_status NOT NULL DEFAULT 'submitted',
  raised_by uuid REFERENCES users(id) NULL,
  decision_reason text NULL,
  decided_by uuid REFERENCES users(id) NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX change_requests_project_id_code_uq ON change_requests (project_id, code);
CREATE INDEX change_requests_project_id_status_ix ON change_requests (project_id, status);
ALTER TABLE change_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE change_requests FORCE ROW LEVEL SECURITY;
CREATE POLICY change_requests_tenant ON change_requests USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);
CREATE TRIGGER change_requests_touch BEFORE UPDATE ON change_requests FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TABLE cr_impacts (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  change_request_id uuid REFERENCES change_requests(id) ON DELETE CASCADE NOT NULL,
  item_type text NOT NULL,
  item_ref text NOT NULL,
  effect impact_effect NOT NULL,
  reason text NOT NULL
);
CREATE UNIQUE INDEX cr_impacts_change_request_id_item_type_item_ref_uq ON cr_impacts (change_request_id, item_type, item_ref);
ALTER TABLE cr_impacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE cr_impacts FORCE ROW LEVEL SECURITY;
CREATE POLICY cr_impacts_tenant ON cr_impacts USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE llm_providers (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  provider llm_provider NOT NULL,
  key_ciphertext bytea NOT NULL,
  key_last4 char(4) NOT NULL,
  config jsonb NOT NULL DEFAULT '{}',
  last_test_passed boolean NULL,
  last_test_at timestamptz NULL,
  added_by uuid REFERENCES users(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX llm_providers_workspace_id_provider_uq ON llm_providers (workspace_id, provider);
ALTER TABLE llm_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE llm_providers FORCE ROW LEVEL SECURITY;
CREATE POLICY llm_providers_tenant ON llm_providers USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE llm_settings (
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  task_type text NOT NULL CHECK (task_type IN ('chat','long_document','vision','code_analysis','embeddings')),
  provider llm_provider NOT NULL,
  model text NOT NULL,
  fallback_provider llm_provider NULL,
  fallback_model text NULL,
  PRIMARY KEY (workspace_id, task_type)
);
ALTER TABLE llm_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE llm_settings FORCE ROW LEVEL SECURITY;
CREATE POLICY llm_settings_tenant ON llm_settings USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE llm_usage (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) NULL,
  provider llm_provider NOT NULL,
  model text NOT NULL,
  day date NOT NULL,
  tokens_in bigint NOT NULL DEFAULT 0,
  tokens_out bigint NOT NULL DEFAULT 0,
  cost_usd numeric(12,4) NOT NULL DEFAULT 0
);
CREATE UNIQUE INDEX llm_usage_workspace_id_project_id_provider_model_d_uq ON llm_usage (workspace_id, project_id, provider, model, day);
ALTER TABLE llm_usage ENABLE ROW LEVEL SECURITY;
ALTER TABLE llm_usage FORCE ROW LEVEL SECURITY;
CREATE POLICY llm_usage_tenant ON llm_usage USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE jobs (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) NULL,
  kind text NOT NULL,
  input_hash text NOT NULL,
  status job_status NOT NULL DEFAULT 'queued',
  progress smallint NOT NULL CHECK (progress BETWEEN 0 AND 100) DEFAULT 0,
  step text NULL,
  result_ref text NULL,
  error text NULL,
  attempts smallint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz NULL
);
CREATE UNIQUE INDEX jobs_project_id_kind_input_hash_uq ON jobs (project_id, kind, input_hash) WHERE status IN ('queued','running');
CREATE INDEX jobs_workspace_id_created_at_ix ON jobs (workspace_id, created_at DESC);
ALTER TABLE jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs FORCE ROW LEVEL SECURITY;
CREATE POLICY jobs_tenant ON jobs USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE agent_tokens (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  project_id uuid REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  name text NOT NULL,
  token_hash text NOT NULL UNIQUE,
  scopes text[] NOT NULL DEFAULT '{agent:read,agent:status}',
  expires_at timestamptz NOT NULL,
  last_used_at timestamptz NULL,
  revoked_at timestamptz NULL,
  created_by uuid REFERENCES users(id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE agent_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent_tokens FORCE ROW LEVEL SECURITY;
CREATE POLICY agent_tokens_tenant ON agent_tokens USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

CREATE TABLE audit_events (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  workspace_id uuid REFERENCES workspaces(id) NOT NULL,
  actor_type text NOT NULL CHECK (actor_type IN ('user','agent','system')),
  actor_id text NOT NULL,
  action text NOT NULL,
  target text NOT NULL,
  metadata jsonb NOT NULL DEFAULT '{}',
  at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX audit_events_workspace_id_at_ix ON audit_events (workspace_id, at DESC);
ALTER TABLE audit_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_events FORCE ROW LEVEL SECURITY;
CREATE POLICY audit_events_tenant ON audit_events USING (workspace_id = current_setting('app.workspace_id')::uuid) WITH CHECK (workspace_id = current_setting('app.workspace_id')::uuid);

ALTER TABLE skills ADD CONSTRAINT skills_active_version_id_fk FOREIGN KEY (active_version_id) REFERENCES skill_versions(id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE documents ADD CONSTRAINT documents_current_version_id_fk FOREIGN KEY (current_version_id) REFERENCES document_versions(id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE spec_pack_revisions ADD CONSTRAINT spec_pack_revisions_pd_version_id_fk FOREIGN KEY (pd_version_id) REFERENCES document_versions(id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE artifacts ADD CONSTRAINT artifacts_current_version_id_fk FOREIGN KEY (current_version_id) REFERENCES artifact_versions(id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE workspaces ENABLE ROW LEVEL SECURITY;
CREATE POLICY workspaces_self ON workspaces USING (id = current_setting('app.workspace_id')::uuid);

-- Append-only rows: versions and audit events are never updated.
CREATE TRIGGER document_versions_append_only BEFORE UPDATE OF content_md, inputs, model ON document_versions FOR EACH ROW EXECUTE FUNCTION forbid_update();
CREATE TRIGGER artifact_versions_append_only BEFORE UPDATE OF content, format ON artifact_versions FOR EACH ROW EXECUTE FUNCTION forbid_update();
CREATE TRIGGER skill_versions_append_only BEFORE UPDATE OF instructions_md, required_questions, output_template_md, checks ON skill_versions FOR EACH ROW EXECUTE FUNCTION forbid_update();
CREATE TRIGGER audit_events_append_only BEFORE UPDATE ON audit_events FOR EACH ROW EXECUTE FUNCTION forbid_update();
