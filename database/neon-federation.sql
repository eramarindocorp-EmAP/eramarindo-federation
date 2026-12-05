-- Eramarindo AI Federation — Neon PostgreSQL schema
CREATE SCHEMA IF NOT EXISTS federation;
CREATE TABLE IF NOT EXISTS federation.agents (
  agent_id text PRIMARY KEY, display_name text NOT NULL, role text NOT NULL,
  provider text, model text, status text NOT NULL DEFAULT 'registered',
  capabilities jsonb NOT NULL DEFAULT '[]'::jsonb, policy jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS federation.tasks (
  task_id uuid PRIMARY KEY, correlation_id uuid NOT NULL, title text NOT NULL,
  description text, task_type text NOT NULL DEFAULT 'general', priority text NOT NULL DEFAULT 'normal',
  status text NOT NULL DEFAULT 'pending_approval', assigned_agent_id text REFERENCES federation.agents(agent_id),
  environment text NOT NULL DEFAULT 'development', requires_approval boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS federation.task_runs (
  run_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), task_id uuid NOT NULL REFERENCES federation.tasks(task_id),
  agent_id text NOT NULL REFERENCES federation.agents(agent_id), environment text NOT NULL DEFAULT 'development',
  status text NOT NULL, input_digest text, output_digest text, started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz, error_code text, evidence jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE TABLE IF NOT EXISTS federation.approval_events (
  event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), approval_id uuid NOT NULL,
  event_type text NOT NULL, actor_principal_id text NOT NULL,
  event_detail jsonb NOT NULL DEFAULT '{}'::jsonb, occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS federation.integration_events (
  event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), correlation_id uuid,
  source_platform text NOT NULL, event_type text NOT NULL, environment text NOT NULL DEFAULT 'development',
  outcome text NOT NULL, payload_digest text, occurred_at timestamptz NOT NULL DEFAULT now(),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE TABLE IF NOT EXISTS federation.agent_messages (
  message_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), task_id uuid UNIQUE,
  sender_agent_id text NOT NULL, recipient_agent_id text NOT NULL, instruction text NOT NULL,
  context jsonb NOT NULL DEFAULT '{}'::jsonb, result jsonb,
  status text NOT NULL DEFAULT 'queued', created_at timestamptz NOT NULL DEFAULT now(), completed_at timestamptz
);
CREATE TABLE IF NOT EXISTS federation.agent_memory (
  memory_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), agent_id text NOT NULL REFERENCES federation.agents(agent_id),
  memory_type text NOT NULL DEFAULT 'knowledge', content text NOT NULL, metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  source_ref text, classification text NOT NULL DEFAULT 'internal', created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz
);
CREATE INDEX IF NOT EXISTS tasks_created_at_idx ON federation.tasks (created_at DESC);
CREATE INDEX IF NOT EXISTS task_runs_task_id_idx ON federation.task_runs (task_id, started_at DESC);
CREATE INDEX IF NOT EXISTS integration_events_correlation_idx ON federation.integration_events (correlation_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS agent_memory_agent_idx ON federation.agent_memory (agent_id, created_at DESC);
INSERT INTO federation.agents (agent_id, display_name, role, provider, status, capabilities, policy)
VALUES
 ('ferguson-a-sinclair','Ferguson A. Sinclair','Strategic Intelligence & AI Orchestration','openai','registered','["reasoning","analysis","research_assistance","strategy","task_intake"]'::jsonb,'{"environment":"development","human_approval_required":true}'::jsonb),
 ('gebriel-nathza','GEBRIEL NATHZA','Strategic Reasoning, Research & Software Engineering','openai','registered','["reasoning","research","software_engineering","review"]'::jsonb,'{"environment":"development","human_approval_required":true}'::jsonb),
 ('oliver-manuel','Oliver Manuel','Executive AI Agent','openai','registered','["executive_coordination","reporting","oversight"]'::jsonb,'{"environment":"development","human_approval_required":true}'::jsonb)
ON CONFLICT (agent_id) DO NOTHING;
