# Development handoff

Updated November 27, 2026.

## Implemented and merged

- Tenant, membership, document and immutable revision foundations with atomic audits.
- Verified upload/download adapters; live AWS remains unconfigured and untested.
- Quarantine lifecycle and local ClamAV protocol/engine checks.
- Durable scan jobs with leases, stale-worker fencing and explicit retries (`bfbee2b`).
- Bounded UTF-8 extraction with exact revision provenance (`8383f96`).
- Bounded DOCX main-body extraction (`5f3ade6`); headers, notes and formatting excluded.

## Current slice

LangGraph contract-review foundation `3297272` passed CI and is merged.
Current branch `feat/aws-terraform-foundation` prepares a personal AWS pilot in
account 690816807114, us-east-1, using ECS (not EKS). The user wants minimum cost.
Project-local AWS config/login caches are excluded from Git and Docker. Setup ran;
Login and Identity have NOT run. No company config was read and no AWS APIs called.
Terraform bootstrap creates a private state bucket; foundation adds a private
versioned document bucket, ECR and an empty ECS cluster, with no running compute.
Foundation also defines a $25 monthly account-wide budget with actual and forecast
alerts. The chosen email is in ignored local tfvars, not committed; alerts are not live.
No apply is authorized by an approved concrete plan yet. Personal non-root login,
identity verification and cost/plan review remain prerequisites to provisioning.
Offline Terraform bootstrap, foundation and bucket module validation pass in Linux;
both mock-provider tests pass. Three fake-CLI credential-isolation/account-guard
tests pass locally, along with formatting and lint checks.
Windows provider IPC currently fails TLS verification; do not disable verification.
Exact-commit CI gates merging this branch.
See infra/README.md and scripts/Invoke-SuitsFlowAws.ps1 for the isolated workflow.

Local Docker image refresh remains blocked by UnknownIssuer when downloading
packages. Trying the container system trust store did not resolve it; no TLS
verification was disabled and the Dockerfile remains unchanged. The local API image
may lag these changes. The development database was last observed empty.
No live AWS calls were made; extraction jobs are tested with in-memory storage.

## Next slices

1. Complete Terraform foundation checks; personal sign-in and identity verification.
2. Add durable review records, audits and background review jobs before API/UI exposure.
3. Add a model adapter and semantic/prompt-injection evaluations; real Bedrock requires personal AWS confirmation.
4. Continue revision upload UI, indexing, production identity and worker supervision.
5. Reconcile private objects orphaned by interrupted uploads.

## Seeing progress and deployment boundaries

The local API explorer is http://127.0.0.1:8000/docs. Rebuild/restart the API after
changes with `docker compose up -d --build api`. The document-library UI runs at
http://127.0.0.1:5173 with `npm run dev` from `frontend/`; see its README for setup.
Sample preview is independent of the backend and is not evidence of live storage.
GitHub Actions records validation for each commit.
Development authentication remains local/test only. Real scanner signature
freshness and production deployment are unverified. Do not inspect, restore or use
company AWS credentials. Personal AWS account/region are confirmed; login, identity verification and an
approved concrete infrastructure plan are still pending.
The September 24 overnight session ended; later work is user-requested interactive
development, not a resumed schedule.
