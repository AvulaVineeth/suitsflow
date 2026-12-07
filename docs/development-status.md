# Development handoff

Updated December 7, 2026.

## Implemented and merged

- Tenant, membership, document and immutable revision foundations with atomic audits.
- Verified upload/download adapters; application S3 integration remains untested.
- Quarantine lifecycle and local ClamAV protocol/engine checks.
- Durable scan jobs with leases, stale-worker fencing and explicit retries (`bfbee2b`).
- Bounded UTF-8 extraction with exact revision provenance (`8383f96`).
- Bounded DOCX main-body extraction (`5f3ade6`); headers, notes and formatting excluded.

## Current slice

LangGraph contract-review foundation `3297272` passed CI and is merged.
The personal AWS pilot foundation is deployed in the dedicated project account in us-east-1.
The account owner applied both reviewed plans and confirmed the private Terraform
state bucket, versioned document bucket, ECR repository, empty ECS cluster and
$25 monthly AWS Budget. The budget sends actual and forecast alerts. The alert
address remains in ignored local settings and private Terraform state.
Both Terraform mock tests passed in Linux. The account owner's PowerShell
session succeeded with live Terraform. The automated session had TLS errors.
See infra/README.md and scripts/Invoke-SuitsFlowAws.ps1 for the isolated workflow.

Local Docker image refresh remains blocked by UnknownIssuer when downloading
packages. Trying the container system trust store did not resolve it; no TLS
verification was disabled and the Dockerfile remains unchanged. The local API image
may lag these changes. The development database was last observed empty.
Extraction jobs are tested with in-memory storage.

## Next slices

1. Verify application access to private S3 with a scoped runtime identity and price the ECS pilot before provisioning compute and PostgreSQL.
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
company AWS credentials. The pilot still needs production authentication and a runtime deployment.
The September 24 overnight session ended; later work is user-requested interactive
development, not a resumed schedule.
