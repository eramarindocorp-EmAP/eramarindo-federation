# Phase 6 — Enterprise Staging Operations

**Release:** 2.3.0-staging  
**Repository:** `eramarindocorp-EmAP/eramarindo-federation`  
**Branch:** `feat/phase6-enterprise-staging-2026-12`  
**Environment:** Vercel Preview only  
**Production:** Not authorized by this change

## Purpose

Establish an isolated, reviewable staging deployment for the existing FM-001 gateway and Development Command Center. This phase does not replace the current FM-001 provider gateway, change the default branch, activate provider billing, or promote a deployment to production.

## Staging boundaries

- Vercel project is dedicated to staging and must remain under the Eramarindo Trinity team.
- Preview deployments must be protected by Vercel team authentication (SSO protection) where supported by the team plan.
- No custom domain is assigned in this phase.
- No production environment variables are copied into Preview.
- Provider allowlist remains empty unless a provider owner approves its data handling, exact model, budget, and credentials.
- Provider secrets are configured only in Vercel encrypted/sensitive environment variables; never in Git.
- No production database migration, employee import, or financial/ERP integration is included.
- FM-001 API bearer authentication remains required for protected API routes.
- The public liveness route is not a readiness, identity, or authorization signal.

## Deployment topology

| Component | Staging choice | Notes |
| --- | --- | --- |
| Source | Existing FM-001 GitHub repository | Feature branch only |
| Runtime | Vercel Node.js Function | Project region `sin1` |
| UI | Existing same-origin Command Center | No cross-origin API |
| Provider gateway | Existing FM-001 adapters | Disabled until approved credentials and allowlist |
| Persistent federation data | Existing authorized registry backend | No schema changes in this release |
| Secrets | Vercel Preview environment | Sensitive values only |
| CI | GitHub Actions | Static checks and unit tests |

## Staging smoke tests

After the Preview deployment reaches READY:

1. Open the Preview URL while authenticated to the Vercel team.
2. Confirm `GET /health` returns HTTP 200 and JSON with service `FM-001`.
3. Confirm `GET /` returns the Command Center HTML.
4. Confirm `GET /v1/providers/status` without a bearer token returns HTTP 401.
5. Confirm `GET /v1/models` without a bearer token returns HTTP 401.
6. Confirm no provider is enabled by default.
7. Confirm logs contain request IDs but no authorization headers, prompts, completions, or provider secrets.
8. Do not perform paid provider calls during smoke testing.

## Required environment variables

| Variable | Preview value | Owner / rule |
| --- | --- | --- |
| `FM001_API_KEY` | Unique random value, at least 32 characters | System owner; sensitive |
| `FM001_ENABLED_PROVIDERS` | Empty until approval | Provider allowlist |
| Provider API keys | Absent by default | Add only after vendor, privacy and spend approval |
| Provider model IDs | Absent by default | Exact approved model identifiers |
| Supabase service credentials, if the current registry path is used | Preview-scoped, least privilege | Database owner; sensitive |
| `NODE_ENV` | Vercel-managed | Do not override unless required |

Never reuse production credentials in Preview. If no Preview credentials exist, keep protected routes unavailable rather than weakening authentication.

## GitHub and Vercel controls

- Keep `main` unchanged in this phase.
- Use a feature branch and Draft Pull Request.
- Require CI to pass before the PR can be marked ready.
- Keep Preview protected by team SSO where the plan supports it.
- Do not assign a custom domain or deploy to Production.
- Do not enable automatic promotion.
- Review branch protection and deployment protection settings in the provider consoles.

## Data and provider activation

The current FM-001 staging target uses its existing provider-registry integration. A separate PostgreSQL/Neon workspace is not automatically substituted into this app: any database migration or adapter must be implemented, reviewed, and tested before connection. This avoids silently splitting registry state across two stores.

## Go-live gates

Production remains blocked until all of the following are evidenced:

1. Founder / executive approval of the exact commit.
2. Technology owner approval.
3. Security review and remediation of critical/high findings.
4. Legal/privacy approval for data and provider processing.
5. Provider owners approve vendor, model, data class and cost budget.
6. Preview smoke tests pass.
7. Backup and rollback plans are tested.
8. Production environment secrets are configured by authorized owners.
9. Required reviewers approve the production deployment.

## Rollback

For Preview issues, pause or delete the Preview deployment/project through Vercel controls. Do not roll back or change the production FM-001 deployment from this staging workflow. Preserve logs and the GitHub commit reference for incident review.


## Execution status — 1 December 2026

| Control | Result | Evidence / next action |
| --- | --- | --- |
| GitHub feature branch | Created | `feat/phase6-enterprise-staging-2026-12` |
| Draft Pull Request | Open | PR #24 targeting `main`; not merged |
| GitHub Actions CI | Passed | Run #46670762614; static checks and unit tests succeeded |
| Vercel team context | Located | Team `Eramarindo Trinity`; Hobby plan |
| Vercel project creation | Blocked | Vercel API returned HTTP 403 Forbidden for project creation. Team administrator must grant project-creation permission or create the staging project in the team console. |
| Vercel Git-linked projects | None visible | Deployment context reported no linked project for this repository; no Preview deployment exists from this Phase 6 branch. |
| Dedicated Neon staging project | Blocked | Neon project-create returned HTTP 400: `organization cannot contain HIPAA projects`, even with `settings.hipaa=false`. No Neon project or database was created. Neon organization policy/support must resolve the creation restriction before retry. |
| Existing Analytics database | Unchanged | Existing project/branches were inspected only; no schema/data changes were run. |
| Google Workspace OIDC | Pending | Requires approved Workspace domain and OAuth client configuration through the secret manager. |
| Provider activation | Disabled | No API key, model, paid traffic, or provider allowlist was enabled. |
| Production | Not authorized | No main-branch merge, Production deployment, custom domain, or production migration. |

### Required unblock actions

1. Vercel team administrator grants project-creation permission to the linked Eramarindo account, or creates the project `eramarindo-fm001-staging` in the Eramarindo Trinity team and links this repository.
2. Neon organization administrator resolves the project-creation policy error and confirms the intended region, plan, and HIPAA eligibility settings for a non-HIPAA staging project.
3. Workspace administrator supplies the approved Google Workspace domain and configures OAuth credentials directly in the authorized secret manager; do not transmit client secrets in chat or commit them to Git.
4. After the project and credentials exist, rerun Preview deployment, database migration on a dedicated staging branch, authenticated smoke tests, and UAT.

The CI pass verifies the existing FM-001 syntax and unit tests only. It is not evidence that Vercel deployment, database connectivity, Workspace sign-in, provider calls, or production readiness have passed.
