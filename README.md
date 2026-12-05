# Eramarindo AI Federation — FM-001

**Development foundation | Version 0.3.0**

FM-001 is the provider-neutral gateway and orchestration engine for connecting OpenAI, DeepSeek, and Google Gemini behind one internal API. This repository is the Development workspace for the Eramarindo AI Federation.

## Governance status

- Environment: **Development only**
- Delivery: feature branch and Draft Pull Request
- Production deployment: **not performed**
- Neon PostgreSQL development branch: **provisioned**
- Supabase task and AI Bridge persistence: **migrated in development code to Neon**
- Production deployment: **not performed**
- Provider API keys or billing: **not created or configured**
- Merge: **not performed**
- Founder approval is required before merge, production promotion, database migration, or enabling paid provider traffic.

## Implemented foundation

- Node.js 22+ HTTP gateway with a PostgreSQL client for Neon-backed federation storage.
- Server-side adapters for OpenAI Chat Completions, DeepSeek Chat Completions, and Gemini generateContent.
- Opt-in provider allowlist; no provider is enabled by default.
- Bearer-token authentication, request size limits, message validation, request timeout, basic rate limiting, and request IDs.
- Liveness endpoint, authenticated provider discovery, structured logs without prompt/completion content.
- Orchestration modes: single provider, parallel comparison, strict-majority exact-text consensus, and ordered fallback.
- Browser-based Eramarindo AI Command Center served by the FM-001 service.
- Vercel Node.js Function adapter preserving the same FM-001 handler and API routes; static Command Center assets under `public/`.
- Authenticated provider readiness endpoint; only enabled/configured booleans are exposed, never provider credentials.
- Deterministic unit tests and GitHub Actions CI.
- Architecture, security baseline, and staged delivery roadmap.

## Quick start

```bash
cp .env.example .env
# Set FM001_API_KEY to a unique random value of at least 32 characters.
# Add provider credentials and model IDs only in your local secret environment.
# Add approved provider names to FM001_ENABLED_PROVIDERS, e.g. openai,deepseek.
npm run check
npm test
npm start
```

The sample environment is intentionally unconfigured. Never commit real secrets or place provider keys in browser code.

## API

- `GET /health` — liveness check.
- `GET /` or `/app` — Development Command Center UI.
- `GET /v1/providers/status` — authenticated provider enablement/configuration status (boolean only).
- `GET /v1/models` — authenticated list of enabled provider identifiers.
- `POST /v1/chat/completions` — single-provider completion.
- `POST /v1/orchestrate` — authenticated orchestration.

Example parallel request:

```json
{
  "plan": { "mode": "parallel", "providers": ["openai", "deepseek", "gemini"] },
  "messages": [{ "role": "user", "content": "Compare the approved alternatives." }]
}
```

Modes:
- `single`: exactly one provider.
- `parallel`: 2–3 providers called concurrently; all outcomes returned.
- `consensus`: declares agreement only when a strict majority returns matching normalized text. This is not semantic or factual verification.
- `fallback`: tries providers in the supplied order and stops at the first successful non-empty response.

Multi-provider modes require the providers to be explicitly enabled. Parallel and consensus requests can generate multiple provider charges after credentials are configured. No provider is enabled by default.

See [Architecture](docs/ARCHITECTURE.md), [Security](docs/SECURITY.md), [Vercel Development Hosting](docs/VERCEL-DEVELOPMENT.md), and [Roadmap](docs/ROADMAP.md).

## Ferguson ↔ Gebriel Nathza AI Bridge

The Development gateway now includes a two-way, sender-authenticated relay at `POST /v1/agents/message`, plus profile/readiness endpoints for Ferguson and Gebriel Nathza. Each agent uses its own OpenAI API key and model configuration; tasks and audit events are persisted in Neon PostgreSQL under the `federation.agent_messages` and `federation.integration_events` tables. See [Bridge API and setup](docs/FERGUSON-GEBRIEL-BRIDGE.md).

The bridge is opt-in and remains unconfigured until the operator provisions the two OpenAI API keys, two sender tokens, FM-001 gateway token, and Neon `DATABASE_URL` and the two OpenAI API keys plus sender tokens in the Development environment. No provider keys are committed.

## Neon development database

The `feat/neon-agent-federation` branch uses `DATABASE_URL` and the `database/neon-federation.sql` schema. Configure the Neon development branch connection string only as a server-side secret in the Vercel Development environment. Never commit it to Git or expose it in browser code. The default production branch is not modified.

## Current limitations

This remains a Development MVP, not a production-ready federation platform. It does not yet include enterprise identity/RBAC, durable audit storage, distributed quotas, streaming, tool execution, semantic response evaluation, retrieval, or deployment automation. The Command Center keeps the gateway token in page memory only and does not store provider credentials in the browser. The in-memory rate limiter is per process only. The bootstrap bearer token is not suitable as enterprise identity.

## Operating principle

**One Gate – One Standard – One Command.**  
**Evidence Before Status. NO SILENT CHANGE.**
