# ⚖️ SuitsFlow

### Enterprise Legal & Compliance AI Platform

**SuitsFlow** is a production-oriented AI platform designed to help legal and compliance teams analyze contracts, retrieve enterprise knowledge, identify risks, and automate controlled workflows using **LLM-powered agents, RAG, and MCP**.

The project is built to demonstrate how modern GenAI systems can be engineered beyond a simple chatbot — with **security, authorization, observability, evaluation, reliability, infrastructure-as-code, and human-in-the-loop controls** treated as first-class architectural concerns.

> **The goal:** Build an enterprise-grade AI agent platform that can reason over legal knowledge, securely interact with enterprise systems, and execute controlled workflows while remaining observable, evaluatable, and governable.

---

## Personal AWS pilot

Terraform for private S3 storage, ECR and an empty ECS cluster is prepared in
[infra/](infra/README.md). Personal-account login and reviewed plans are required
before provisioning. Running compute and database infrastructure are a later stage.

## LangGraph implementation status

An internal contract-review graph now loads authorized saved text, calls an injected
model, validates exact quotations, and rechecks access. Tests use fake models;
Bedrock, durable review records, and review API/UI integration are still pending.
See [the graph learning guide](docs/learning-review-graph.md).

## Try the document library

The React document-library UI is available locally at http://127.0.0.1:5173 after
running `npm ci` and `npm run dev` from `frontend/`. It starts in a clearly
labeled sample preview; no backend or AWS account is required for that preview.
See [frontend setup](frontend/README.md) and the
[UI learning guide](docs/learning-document-library.md).

## 🚀 Why SuitsFlow?

Enterprise AI applications have challenges that go far beyond calling an LLM.

A production system needs to answer questions such as:

* How does an agent access enterprise data safely?
* When should the system use RAG versus structured data?
* How are tool calls authorized?
* How do we prevent retrieved documents from becoming malicious instructions?
* How do we evaluate whether an agent's answer is actually correct?
* How do we observe LLM latency, token usage, cost, and failures?
* How do we recover from failed multi-step workflows?
* How do we safely allow an AI system to perform actions?
* How do we introduce human approval for high-impact decisions?
* How do we deploy and reproduce the entire platform through infrastructure-as-code?

SuitsFlow is designed around these questions.

---

# 🧠 Core Capabilities

### 📄 Enterprise Document Intelligence

* Contract and policy ingestion
* Document versioning
* Document metadata
* Text extraction and chunking
* Embedding generation
* Semantic and hybrid retrieval
* Source-grounded responses
* Citation generation

### 🤖 AI Agent Workflows

Built with **LangGraph** and **Amazon Bedrock** to support stateful workflows such as:

* Contract analysis
* Compliance reviews
* Legal risk identification
* Enterprise knowledge Q&A
* Contract expiration analysis
* Legal review workflows

### 🔌 MCP Enterprise Tool Layer

SuitsFlow uses **Model Context Protocol (MCP)** to expose controlled enterprise capabilities to AI agents.

Example tools:

```text
search_contracts()
get_contract()
get_contract_clauses()
get_expiring_contracts()

search_policies()
get_policy()
check_compliance_requirement()

create_review_task()
assign_reviewer()
update_review_status()
```

The agent does **not** directly access databases or internal services.

Instead:

```text
Agent
   ↓
MCP Tool
   ↓
Authorization
   ↓
Business Logic
   ↓
Repository
   ↓
Enterprise Data
```

This provides a clear security and abstraction boundary between AI reasoning and enterprise capabilities.

---

# 🏗️ Architecture

```text
                         ┌─────────────────────┐
                         │   React / TypeScript│
                         │         UI          │
                         └──────────┬──────────┘
                                    │
                                    ▼
                         ┌─────────────────────┐
                         │     API Gateway     │
                         └──────────┬──────────┘
                                    │
                                    ▼
                         ┌─────────────────────┐
                         │      FastAPI        │
                         │    AI Platform      │
                         └──────────┬──────────┘
                                    │
                    ┌───────────────┼────────────────┐
                    │               │                │
                    ▼               ▼                ▼
                  Auth          Agent API        Document API
                    │               │                │
                    │               ▼                ▼
                    │        ┌─────────────┐        S3
                    │        │  LangGraph  │         │
                    │        │   Runtime   │         ▼
                    │        └──────┬──────┘    Processing
                    │               │
                    │       ┌───────┼────────┐
                    │       │       │        │
                    │       ▼       ▼        ▼
                    │      RAG     MCP     Workflow
                    │       │       │        │
                    │       │       ▼        │
                    │       │   MCP Server   └──────┐
                    │       │       │               │
                    │       │   ┌────────┼──────┐   │
                    │       │   ▼        ▼      ▼   │
                    │       │ Contract Policy Task  │
                    │       │   Tools  Tools Tools  │
                    │       │       │               │
                    └───────┼───────┼───────────────┘
                            │       │
                            ▼       ▼
                    ┌──────────────────────┐
                    │   Enterprise Data    │
                    │                      │
                    │ PostgreSQL / S3 /    │
                    │ Vector Store / Redis │
                    └──────────────────────┘


                     ┌─────────────────────┐
                     │    AWS Bedrock      │
                     │   Claude Models     │
                     └──────────┬──────────┘
                                │
                                ▼
                         LLM Inference


        ┌───────────────────────────────────────────────┐
        │              AI OPERATIONS                    │
        │                                               │
        │ Langfuse │ Evaluation │ OpenTelemetry         │
        │ CloudWatch │ Prompt Versioning                │
        └───────────────────────────────────────────────┘


        ┌───────────────────────────────────────────────┐
        │               PLATFORM                        │
        │                                               │
        │ Terraform │ Docker │ CI/CD │ ECS │ Lambda     │
        │ IAM │ Secrets Manager │ API Gateway           │
        └───────────────────────────────────────────────┘
```

---

# 🔑 Architectural Principles

SuitsFlow follows several principles that guide the system design.

### 1. LLMs never directly access enterprise databases

AI models interact with enterprise capabilities through controlled application interfaces and MCP tools.

### 2. LLMs never determine authorization

Authentication and authorization are enforced deterministically by the application.

```text
JWT
 ↓
Identity
 ↓
Tenant
 ↓
RBAC
 ↓
Permission
 ↓
Tool / Data Access
```

### 3. Retrieved documents are untrusted data

Documents may contain instructions intended to manipulate the model.

Therefore:

> **Retrieved content is treated as data, not authority.**

### 4. State-changing actions require authorization

The agent can propose an action, but sensitive operations can require explicit approval.

```text
Agent
 ↓
Action Proposal
 ↓
Authorization
 ↓
Human Approval
 ↓
MCP Tool
 ↓
Enterprise System
```

### 5. Prefer deterministic workflows where possible

Agents are used where reasoning is valuable.

Deterministic application logic is preferred where behavior can be explicitly defined.

### 6. Every AI execution should be observable

We track:

* model
* prompt version
* latency
* tokens
* estimated cost
* retrieval
* tool calls
* errors
* evaluation results

### 7. AI behavior must be evaluated

Traditional unit tests are insufficient for generative AI systems.

SuitsFlow includes dedicated evaluation pipelines for:

* RAG quality
* answer correctness
* citation accuracy
* tool selection
* tool arguments
* workflow completion
* security behavior
* regression detection

### 8. Infrastructure should be reproducible

AWS infrastructure is managed through Terraform rather than relying on manually configured environments.

---

# 🧩 Major Use Cases

## 1. Enterprise Legal Q&A

**Question:**

> What is our data retention policy?

```text
User
 ↓
FastAPI
 ↓
LangGraph
 ↓
RAG
 ↓
Authorized Documents
 ↓
Claude / Bedrock
 ↓
Answer + Citations
```

---

## 2. Contract Expiration Search

**Question:**

> Which contracts expire within 90 days?

The system recognizes that this is structured-data retrieval rather than a semantic knowledge question.

```text
User
 ↓
Agent
 ↓
MCP
 ↓
Contract Tool
 ↓
PostgreSQL
 ↓
Results
 ↓
LLM Summary
```

---

## 3. Contract Risk Analysis

**Question:**

> Analyze the Acme contract and identify potential legal risks.

```text
Contract
   ↓
Contract Retrieval
   ↓
Clause Extraction
   ↓
Policy Retrieval
   ↓
Risk Analysis
   ↓
Validation
   ↓
Risk Report
   ↓
Citations
```

---

## 4. Compliance Review

**Question:**

> Check this vendor contract against our company compliance policies.

```text
              Contract
                  │
          ┌───────┴────────┐
          ▼                ▼
    Contract RAG       Policy RAG
          │                │
          └───────┬────────┘
                  ▼
             Comparison
                  │
                  ▼
            Risk Findings
                  │
                  ▼
         Compliance Report
```

---

## 5. Human-in-the-Loop Legal Workflow

**Request:**

> Create a legal review task for this high-risk contract.

```text
User Request
     ↓
Agent
     ↓
Risk Analysis
     ↓
Action Proposal
     ↓
Authorization
     ↓
Human Approval
     ↓
MCP
     ↓
Create Review Task
```

The system deliberately separates **AI recommendation** from **business action execution**.

---

# 🛡️ Security Architecture

Security is treated as part of the AI architecture rather than an afterthought.

### Authentication

* OAuth / JWT
* User identity
* Tenant context

### Authorization

* RBAC
* Tenant isolation
* Resource-level permissions
* MCP tool authorization

### AWS Security

* IAM
* Secrets Manager
* Encryption
* Least-privilege access

### AI Security

* Prompt injection defense
* Untrusted document handling
* Tool authorization
* Output validation
* Sensitive-data controls

### Auditability

Important operations are recorded for investigation and compliance.

---

# 📊 AI Evaluation

SuitsFlow includes an evaluation framework designed to measure both **AI quality** and **agent behavior**.

### RAG Evaluation

```text
Retrieval Relevance
Context Precision
Context Recall
Faithfulness
Answer Correctness
Citation Accuracy
```

### Agent Evaluation

```text
Task Completion
Tool Selection Accuracy
Tool Argument Accuracy
Workflow Success Rate
Failure Recovery
Unnecessary Tool Calls
```

### Production Metrics

```text
Latency
Token Usage
Estimated Cost
Error Rate
Timeout Rate
Model Usage
```

Evaluation results can be compared across:

```text
Prompt Version
       ↓
Model Version
       ↓
Agent Version
       ↓
Evaluation Dataset
```

This allows AI changes to be treated as measurable engineering changes rather than subjective improvements.

---

# 👀 Observability

SuitsFlow uses separate observability mechanisms for traditional application behavior and LLM behavior.

### Application Observability

* OpenTelemetry
* CloudWatch
* structured logs
* distributed traces
* application metrics

### AI Observability

* Langfuse
* LLM traces
* prompt versions
* token usage
* latency
* tool calls
* retrieval context
* evaluation scores

Example trace:

```text
Request
  │
  └── LangGraph Run
        │
        ├── Intent Classification
        │
        ├── Retrieval
        │     └── Vector Store
        │
        ├── Claude
        │
        ├── MCP Tool
        │     └── PostgreSQL
        │
        └── Final Response
```

---

# ☁️ AWS Architecture

SuitsFlow is designed around an AWS-native deployment model.

| AWS Service       | Purpose                            |
| ----------------- | ---------------------------------- |
| Amazon Bedrock    | LLM inference                      |
| ECS/Fargate       | FastAPI and agent services         |
| API Gateway       | API entry point                    |
| Lambda            | Event-driven/background processing |
| S3                | Document storage                   |
| Aurora/PostgreSQL | Transactional data                 |
| Redis             | Caching and short-lived state      |
| DynamoDB          | Agent/workflow state               |
| IAM               | Access control                     |
| Secrets Manager   | Secrets                            |
| CloudWatch        | Infrastructure observability       |

Infrastructure is provisioned using:

**Terraform**

and services are packaged using:

**Docker**

---

# 🛠️ Technology Stack

### AI / GenAI

* Python
* Amazon Bedrock
* Claude
* LangChain
* LangGraph
* MCP
* RAG
* Embeddings
* LLM Evaluation

### Backend

* FastAPI
* Pydantic v2
* Async Python
* SQLAlchemy
* PostgreSQL / Aurora

### Data

* PostgreSQL
* S3
* Vector Store
* Redis
* DynamoDB

### Cloud

* AWS Bedrock
* ECS/Fargate
* Lambda
* API Gateway
* S3
* IAM
* Secrets Manager
* CloudWatch

### Infrastructure

* Terraform
* Docker
* GitHub Actions
* CI/CD

### Observability

* Langfuse
* OpenTelemetry
* CloudWatch

### Frontend

* React
* TypeScript

---

# 📁 Repository Structure

```text
suitsflow/
│
├── apps/
│   ├── api/
│   │   └── FastAPI service
│   │
│   ├── agent/
│   │   └── LangGraph agent runtime
│   │
│   ├── mcp-server/
│   │   └── Enterprise MCP tools
│   │
│   └── web/
│       └── React application
│
├── packages/
│   ├── domain/
│   ├── security/
│   ├── retrieval/
│   ├── evaluation/
│   └── observability/
│
├── infrastructure/
│   └── terraform/
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── evaluation/
│   └── security/
│
├── docs/
│   ├── architecture/
│   ├── decisions/
│   ├── api/
│   └── evaluation/
│
├── scripts/
│
├── docker/
│
├── .github/
│   └── workflows/
│
├── docker-compose.yml
├── pyproject.toml
└── README.md
```

---

# 🗺️ Development Roadmap

SuitsFlow is being developed incrementally to demonstrate production AI engineering practices.

### Phase 1 — Foundation

* [ ] Repository architecture
* [ ] FastAPI service
* [ ] PostgreSQL
* [ ] SQLAlchemy async layer
* [ ] Pydantic v2
* [ ] Authentication
* [ ] Contract APIs
* [ ] Docker development environment

### Phase 2 — Document Intelligence

* [ ] S3 document storage
* [ ] Document ingestion
* [ ] Text extraction
* [ ] Chunking
* [ ] Embeddings
* [ ] Vector retrieval
* [ ] Metadata filtering
* [ ] Citations

### Phase 3 — GenAI

* [ ] Amazon Bedrock
* [ ] Claude
* [ ] LangChain
* [ ] LangGraph
* [ ] Agent state
* [ ] Contract analysis workflow
* [ ] Compliance workflow

### Phase 4 — MCP

* [ ] MCP server
* [ ] Contract tools
* [ ] Policy tools
* [ ] Task tools
* [ ] Tool authorization
* [ ] Tool failure handling

### Phase 5 — Enterprise Security

* [ ] OAuth/JWT
* [ ] RBAC
* [ ] Tenant isolation
* [ ] Resource-level authorization
* [ ] Prompt injection protection
* [ ] Audit logging
* [ ] Secrets management

### Phase 6 — Production Infrastructure

* [ ] Terraform
* [ ] AWS networking
* [ ] ECS/Fargate
* [ ] API Gateway
* [ ] Lambda
* [ ] CI/CD
* [ ] Environment management

### Phase 7 — Observability

* [ ] OpenTelemetry
* [ ] CloudWatch
* [ ] Langfuse
* [ ] LLM tracing
* [ ] Cost tracking
* [ ] Latency tracking

### Phase 8 — AI Evaluation

* [ ] Golden dataset
* [ ] RAG evaluation
* [ ] Agent evaluation
* [ ] Tool evaluation
* [ ] Security evaluation
* [ ] Regression testing
* [ ] Prompt version comparison

### Phase 9 — Governance & Reliability

* [ ] Human-in-the-loop
* [ ] Workflow persistence
* [ ] Retries
* [ ] Timeouts
* [ ] Idempotency
* [ ] Failure recovery
* [ ] AI governance controls

---

# 🎯 Engineering Goals

SuitsFlow is intentionally designed to demonstrate the engineering capabilities required to build and operate modern enterprise AI systems:

```text
Software Engineering
        +
System Design
        +
Generative AI
        +
Agent Architecture
        +
RAG
        +
MCP
        +
AWS
        +
Security
        +
Observability
        +
Evaluation
        +
Infrastructure
        +
Reliability
```

The project prioritizes **engineering depth over feature count**.

---

# 📚 Architecture Documentation

Detailed architecture decisions will be documented as the system evolves.

Planned documentation includes:

* System Architecture
* Domain Model
* Data Architecture
* RAG Architecture
* Agent Architecture
* MCP Architecture
* Security Architecture
* AWS Architecture
* Evaluation Strategy
* Observability Strategy
* AI Governance
* Architecture Decision Records (ADRs)

---

# 👨‍💻 Project Status

🚧 **Active development**

SuitsFlow is being built as a hands-on exploration of production-grade enterprise AI engineering patterns.

The implementation and architecture will evolve incrementally as new capabilities are introduced and evaluated.

---

## ⭐ Key Technologies

`Python` `FastAPI` `Pydantic` `LangChain` `LangGraph` `MCP` `RAG` `Amazon Bedrock` `Claude` `AWS` `PostgreSQL` `Redis` `DynamoDB` `S3` `Terraform` `Docker` `ECS` `Lambda` `React` `TypeScript` `Langfuse` `OpenTelemetry` `CI/CD`

---

## 📌 Disclaimer

SuitsFlow is an independent engineering project created for learning, experimentation, and demonstration of enterprise AI architecture patterns. It is not affiliated with or endorsed by any Company/Organization.

---

## Local development

The first application slice is a FastAPI service with liveness and readiness endpoints. Python 3.11 is the supported local runtime.

```bash
python -m pip install uv==0.11.28
uv sync --locked --extra dev
uv run --no-sync uvicorn suitsflow.main:app --reload
```

Then visit `http://localhost:8000/api/v1/health`.

Settings have local defaults; optionally copy `.env.example` to `.env` (PowerShell:
`Copy-Item .env.example .env`). Dependencies are resolved in the committed `uv.lock`;
update it deliberately when changing dependencies. If your network uses a trusted
system certificate, use `uv --system-certs sync --locked --extra dev`.

`/api/v1/health` checks process liveness. `/api/v1/ready` executes a PostgreSQL query
and returns 503 if the database is unavailable or exceeds the configured timeout
(default three seconds). Readiness checks connectivity, not migration currency.

To run the API with local PostgreSQL:

```bash
docker compose up -d postgres
docker compose build api
docker compose run --rm api alembic upgrade head
docker compose up -d api
```

Run the quality suite before committing:

```bash
uv run --no-sync ruff format --check src tests migrations
uv run --no-sync ruff check src tests migrations
uv run --no-sync mypy src
uv run --no-sync pytest
```

### Database migrations and integration tests

For a locally running API, start PostgreSQL and apply migrations with
`uv run --no-sync alembic upgrade head`. Migrations read `SUITSFLOW_DATABASE_URL`
from the environment or `.env`. Apply them once as a deployment step before
starting API workers; application startup does not create or modify tables.

The initial migration creates `tenants` with UUID identifiers, timezone-aware
timestamps, a nonblank name, and an `active` or `suspended` status. UUIDs are assigned
by the ORM; direct SQL inserts must supply one. SQLAlchemy updates `updated_at` on
ORM updates; direct SQL writers must set it explicitly. Tenant-scoped authorization
and additional domain tables will be implemented in subsequent slices.

Sessions are scoped to a request. Services explicitly commit successful transactions;
session cleanup rolls back uncommitted changes. A session must not be shared across
concurrent tasks. The application disposes its connection pool on shutdown.

Integration tests need an **empty, disposable database** whose name ends in `_test`.
They apply migrations, exercise constraints and transactions, verify readiness,
check model/schema drift, and downgrade/upgrade before removing the test schema.
CI supplies a dedicated PostgreSQL 16 service. To run locally in PowerShell:

```powershell
docker compose --profile test up -d --wait postgres-test
$env:SUITSFLOW_TEST_DATABASE_URL = "postgresql+asyncpg://suitsflow:suitsflow@localhost:5433/suitsflow_test"
uv run --no-sync pytest
docker compose --profile test stop postgres-test
```

Without `SUITSFLOW_TEST_DATABASE_URL`, PostgreSQL integration tests are skipped.
To add a migration, edit the models, run
`uv run --no-sync alembic revision --autogenerate -m "describe change"`, and review
the generated upgrade and downgrade before applying it. `alembic check` detects
model/schema drift. Downgrading revision `0001` deletes the tenant table and its data;
use downgrade only against disposable development databases.

### Tenant access development slice

`GET /api/v1/tenants/{tenant_id}` follows route → service → repository boundaries.
Only a `tenant_admin` can read the administrative details of their own active tenant.
Missing or invalid credentials return 401. Unknown or disabled users, inactive tenant
membership, and insufficient roles return 403. With valid membership, inaccessible
or nonexistent target tenants return the same 404 response. Tenant and role
headers do not select an identity or change access. The repository applies the
authenticated tenant scope to its query, and services enforce the role policy.

Authentication is disabled by default: protected routes return 401 until a provider
is configured. This slice supplies an **opt-in local development provider**, using
one opaque bearer token mapped to one server-configured user and tenant identity. It is not JWT or
OAuth authentication and cannot be enabled in staging or production. Verified
production identity and richer policies remain separate implementation work.
Tenant creation and membership administration APIs are not exposed yet.

For the locally running `uvicorn` process, set these values in `.env`:

```dotenv
SUITSFLOW_DEVELOPMENT_AUTH_ENABLED=true
SUITSFLOW_DEVELOPMENT_AUTH_TOKEN=<random token of at least 32 characters>
SUITSFLOW_DEVELOPMENT_USER_ID=<existing active user UUID in the selected tenant>
SUITSFLOW_DEVELOPMENT_TENANT_ID=<existing active tenant UUID>
```

Generate a token with `python -c "import secrets; print(secrets.token_urlsafe(32))"`.
Keep it in the ignored `.env` file. The user must exist in `users` within the selected
tenant and have a `tenant_admin` assignment through `roles` and `user_roles` to read
tenant administration. Roles are read from PostgreSQL on every request; the former
`SUITSFLOW_DEVELOPMENT_ROLE` setting no longer grants access and should be removed.
Supply `Authorization: Bearer <token>` when calling the endpoint. The
Compose API does not inherit these opt-in settings; use the local `uvicorn` process
for this development flow. Integration tests provision their own tenants and exercise
successful reads, denied roles, cross-tenant access attempts, and suspended tenants.

Migration `0002` adds tenant-owned users, roles, and assignments. User emails must be
trimmed and lowercase, with uniqueness within a tenant. Supported roles are
`tenant_admin` and `member`; tenant administration currently requires `tenant_admin`.
Composite foreign keys prevent a user from receiving a role from another tenant,
and restrictive delete rules prevent accidental removal of referenced records.
Disabling a user, suspending a tenant, or revoking roles affects subsequent requests
without restarting the API. There are no membership mutation endpoints yet.
Apply `alembic upgrade head` before using the endpoint; existing tenant rows are
preserved, but users and role assignments must be explicitly provisioned. Downgrading
to `0001` preserves tenants and removes membership data.

### Audited tenant updates

`PATCH /api/v1/tenants/{tenant_id}` accepts `{"name": "New tenant name"}` for an
active tenant administrator in that tenant. Names are trimmed and must contain
1–255 characters; unknown fields are rejected. Tenant status and membership cannot
be changed through this endpoint.

Migration `0003` adds `audit_logs`. Each successful name change and its audit record
commit in one transaction. If audit writing fails, the name change rolls back.
Row locking serializes concurrent updates so each record captures the correct
previous and new name. Repeating the current name returns it without adding a log.
Records include tenant, actor, action, resource, timestamp, and name before/after;
bearer tokens and arbitrary request bodies are not stored.

A PostgreSQL trigger rejects audit `UPDATE`, `DELETE`, and `TRUNCATE`. Composite
foreign keys require the actor to belong to the audited tenant. This is protection
against application mistakes, not tamper-proof storage against a database owner or
superuser, who can disable triggers or drop tables. Production deployment still
needs a restricted runtime database role distinct from the migration owner.
Downgrading to `0002` removes audit history and should only be done in a disposable
development database. Audit retrieval and broader read/denial auditing remain future work.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the feature-branch and merge workflow.

### Document and version metadata

Migration `0004` adds tenant-owned `documents` and `document_versions`. Administrators
can register document records and revision metadata; members and administrators can
read records in their own tenant. Empty or unknown role sets grant no document access.
All operations also require active database-backed tenant membership.

| Endpoint | Purpose | Required role |
| --- | --- | --- |
| `POST /api/v1/documents` | Register a draft document | `tenant_admin` |
| `GET /api/v1/documents` | List this tenant's documents | `member` or `tenant_admin` |
| `GET /api/v1/documents/{id}` | Read document metadata | `member` or `tenant_admin` |
| `POST /api/v1/documents/{id}/versions` | Register revision metadata | `tenant_admin` |
| `GET /api/v1/documents/{id}/versions` | List revision metadata | `member` or `tenant_admin` |

Document registration accepts `name` (trimmed, 1–255 characters) and `document_type`
(`contract`, `policy`, or `other`). Version registration accepts `mime_type`,
`file_size` (1–104857600 bytes), and `checksum` (64 lowercase SHA-256 hex characters).
Supported media types are PDF, plain text, and DOCX. At registration these are
**caller-declared metadata**, not verified file contents. No storage key or upload
URL is accepted or returned. Documents remain `draft`; text extraction is described below, while broader
ready-state transitions remain future slices. The version creator is recorded as
`created_by`, not as a verified uploader.

Tenant and creator IDs come from the authenticated principal. Unknown request fields
are rejected. A cross-tenant or nonexistent document returns the same 404. List
endpoints support `limit` (default 50, maximum 100) and `offset` (0–100000).
Documents sort newest first, with IDs breaking timestamp ties; versions sort by number.

Version numbers are assigned by the server while holding the document row lock.
Database uniqueness and composite foreign keys protect revision numbering and
same-tenant document/creator relationships. Metadata and its audit record commit
together; failed auditing rolls both back. Each accepted registration is a new
revision, even if its checksum matches a prior revision. Requests are not yet
idempotent, so retrying a successful registration creates another record.
There are no document deletion or version-edit endpoints. Restrictive foreign keys
preserve referenced records. Audit events record identifiers and version numbers,
not document names, contents, or hashes. Downgrading to `0003` removes document and
version metadata while retaining the earlier tenant and audit tables.

### Verified file uploads to S3

Migration `0005` adds a nullable storage reference to each revision. Existing
revisions keep `uploaded_at: null` until their bytes have been accepted. Run
`alembic upgrade head` before starting the updated API.

`PUT /api/v1/documents/{document_id}/versions/{version_id}/content` accepts the raw
file body (not multipart) from a tenant administrator. Send the exact registered
`Content-Type` and the usual bearer token. The server checks tenant scope before
reading the stream, then verifies the exact byte count and SHA-256. The registered
size limits streaming to at most 100 MiB; the body has a configurable 120-second
receive timeout and spools to temporary disk after 2 MiB. Temporary data is closed
on success or failure. Provision sufficient temporary space and ingress concurrency
limits when deploying; this is an API-proxied upload, not a presigned direct upload.

Basic format checks require a PDF signature, valid UTF-8 text without NULs, or a
readable DOCX ZIP containing its core entries. DOCX checks cap entries at 2,000 and
total uncompressed size at 200 MiB. These checks do not establish full document
validity or scan for malware. Uploads do not mark documents ready for processing.

To enable storage for a local API process, configure an existing **private** bucket:

```dotenv
SUITSFLOW_S3_BUCKET=<private bucket name>
SUITSFLOW_S3_PROFILE=suitsflow-personal
SUITSFLOW_S3_EXPECTED_BUCKET_OWNER=<personal account ID, 12 digits>
SUITSFLOW_S3_REGION=us-east-1
SUITSFLOW_UPLOAD_TIMEOUT_SECONDS=120
```

Local/test storage requires an explicitly selected named profile through
`SUITSFLOW_S3_PROFILE`; it will not silently select the workstation's default
profile. Set up a separate personal profile when live integration is needed; do
not reuse company credentials. Do not paste credentials into chat or commit them.
`SUITSFLOW_S3_EXPECTED_BUCKET_OWNER` is required in every environment and is sent
with each S3 read/write to reject a bucket belonging to a different account.
Deployed workloads may omit the profile to use a workload role. These settings
select an account; they do not create credentials or modify AWS configuration.
Missing account configuration returns 503 before creating an AWS client. The application does not create
buckets, enable public access, or change bucket policies. Configure S3 Block Public
Access and bucket encryption; the application honors bucket default encryption.
The runtime needs `s3:PutObject` on the dedicated object prefix, plus any permissions
required by the bucket's KMS configuration. No cloud account has been provisioned
by this change. Storage is disabled when `SUITSFLOW_S3_BUCKET` is unset and returns
503. The Compose API does not forward these settings or host AWS credentials;
use the local API process for this development flow.

The server chooses a unique tenant/document/revision/attempt key, sends S3 the
SHA-256 checksum, and uses a conditional write to avoid replacing an existing
object. It records the returned S3 version ID when available. S3 bucket versioning
is optional and independent from application revision numbering. Neither bucket
names nor object keys appear in API responses.

After validation, a revision row lock serializes concurrent uploads. Membership is
checked again after the request body arrives. A successful upload returns 200 with
`uploaded_at`; repeating the same valid upload returns the existing result without
another S3 write or audit event. A different body returns 422. Missing or foreign
revisions return 404, receive timeouts 408, and storage failures 503. Registration
of a new revision remains a separate, non-idempotent POST operation.

The storage reference and `document.version_uploaded` audit event commit together.
S3 and PostgreSQL cannot share that transaction: a database failure, interrupted
process, or uncertain S3 response can leave a private unreferenced object. The API
does not delete objects on failure because a lost commit acknowledgement may mean
the reference actually committed. Retry the same PUT to recover. Reconciliation
and orphan cleanup are future operational work; do not apply blanket expiration
to this prefix because it also contains referenced documents. Downgrading to `0004`
removes references but does not delete S3 objects.

Tests use real disposable PostgreSQL plus an in-memory object store, and AWS SDK
stubs verify S3 request parameters and error handling. They do not contact AWS.
A deployed scanner with current signatures and a live private-bucket smoke test
remain required before production use. Live AWS testing is deferred until the personal profile and bucket
are explicitly configured and confirmed. Tests isolate AWS configuration files,
clear credential environment variables, and reject unstubbed AWS HTTP requests.


### Authenticated document downloads

`GET /api/v1/documents/{document_id}/versions/{version_id}/content` permits active
members and administrators to download an uploaded revision in their own tenant.
Missing/foreign revisions return 404; a registered revision with no upload returns
409. Missing objects, denied S3 reads, and integrity failures return a generic 503.
The endpoint accepts no storage key, bucket, or S3 version from the caller.

The adapter requests the stored S3 version ID when present and verifies the whole
file's size and SHA-256 before returning any bytes. Unversioned objects are also
verified, so replacement content cannot silently become a different revision.
Downloads spool to temporary disk after 2 MiB and release the database connection
before S3 I/O. A bounded read uses 64 KiB chunks, a 30-second socket timeout, and a
120-second transfer deadline checked between chunks. The temporary file is closed
on storage failure, response completion, or client disconnect. Downloads consume
local temporary disk and bandwidth; configure ingress concurrency limits.

Responses use `application/octet-stream`, `Content-Disposition: attachment`,
`X-Content-Type-Options: nosniff`, and `Cache-Control: no-store`. Filenames use the
document UUID and revision number. Only revisions with a committed clean scan can be downloaded. A clean verdict
is not a guarantee that a file is safe to open. There are no
public/presigned URLs, range responses, or download audit events in this slice.
Access is checked at request admission; it does not cancel an in-flight transfer
when membership is revoked later.

The personal runtime role will also need `s3:GetObject` for unversioned reads and
`s3:GetObjectVersion` for stored version IDs, plus applicable KMS decrypt permission.
See the [AWS GetObject reference](https://docs.aws.amazon.com/AmazonS3/latest/API/API_GetObject.html)
for version and expected-owner behavior. No additional database migration is needed.


### Quarantine and malware-scan lifecycle

Migration `0006` adds `content_status` and `scanned_at` to version metadata.
Existing uploads become `pending_scan` and can no longer be downloaded until
scanned. New registrations start as `pending_upload`; a verified upload transitions
to `pending_scan`. Database checks require timestamps and upload references to agree
with the state. Apply the migration before deploying this API version. Downgrading
removes scan state and restores the older API's lack of scan gating; do not use
that as a way to release quarantined files.

`POST /api/v1/documents/{document_id}/versions/{version_id}/scan` requires an active
tenant administrator. It reads and integrity-verifies the recorded object, streams
those bytes to the configured scanner, and records `clean`, `rejected`, or
`scan_failed` with a timestamp and an audit event. A successful request returns 200
with the resulting metadata, including `scan_failed` when storage or scanning was
unavailable. Check `content_status`, not just the HTTP status. A missing upload
returns 409; foreign or missing versions return 404. Members cannot request scans
or set verdicts. Download returns 409 for every state except `clean`.

Retries of `scan_failed` run a new scan. Repeating a terminal `clean` or `rejected`
result is idempotent and adds no audit event. Submit a new revision for a replacement
file; there is no manual override or rescan of terminal verdicts in this slice.
Row locking serializes scans, and an audit failure rolls back the verdict. This
initial scan endpoint is synchronous and holds the revision lock during bounded
storage and scanner I/O. It does not schedule automatic background scans yet.
A crash leaves the prior pending/failed state and can be retried.

The adapter uses ClamAV's [INSTREAM protocol](https://docs.clamav.net/manual/Usage/ClamdProtocol.html).
It sends bytes, never local filenames, and fails closed on timeouts, malformed
responses, limit errors, or disconnected sockets. The scanner is disabled by
default: set `SUITSFLOW_CLAMAV_HOST`, optionally `SUITSFLOW_CLAMAV_PORT` (3310), and
`SUITSFLOW_CLAMAV_TIMEOUT_SECONDS` (120) for a trusted private daemon. Missing
configuration returns 503 without approving content. Raw scanner output and
signature names are not exposed in API responses or audit logs.

ClamAV TCP has no built-in authentication or encryption: never expose it publicly.
The operator must keep signature updates healthy, enable alerts for exceeded scan
limits and encrypted content, and configure `StreamMaxLength`/`MaxFileSize` for at
least the API's 100 MiB limit and suitable archive scan limits. These settings are
critical because a skipped scan must not be treated as a clean result. The production daemon and signature freshness remain deployment responsibilities.
Tests exercise the full lifecycle with PostgreSQL and fake storage/scanner adapters;
the optional local real-engine suite below verifies the protocol separately.


### Local real-engine scanner tests

The dedicated Compose file starts ClamAV 1.4.6 from an image pinned by digest. It
loads only harmless custom signatures from `tests/fixtures/clamav/database`, not a
production virus database. The daemon runs unprivileged with a read-only filesystem,
bounded memory, no signature updater, and a port published only on loopback. Pulling
the image requires Docker Hub access; running these tests does not use AWS.
This test daemon is **not a production malware scanner** and must not be selected
as the scanner for real documents.

```powershell
docker compose -p suitsflow-scanner-test -f docker-compose.scanner-test.yml up -d --wait --wait-timeout 60 clamav-test
$env:SUITSFLOW_TEST_CLAMAV_PORT = "3311"
uv run pytest tests/integration/test_clamav.py
Remove-Item Env:SUITSFLOW_TEST_CLAMAV_PORT
docker compose -p suitsflow-scanner-test -f docker-compose.scanner-test.yml down
```

CI runs this suite alongside the database tests. Local tests skip it when the
explicit test port is unset. The checks cover ordinary content, custom signature
detection, scanning inside ZIPs, stream-limit failures, and application-side
archive limits. No real malware fixture is stored or downloaded.

Real-engine verification found that an oversized compressed ZIP member could
receive an OK result despite `AlertExceedsMax`. The application therefore rejects
files above `SUITSFLOW_CLAMAV_MAX_FILE_BYTES` and ZIPs whose direct members exceed
that limit, whose direct expanded size plus archive size exceeds
`SUITSFLOW_CLAMAV_MAX_SCAN_BYTES`, or which contain more than 2,000 entries before
sending them to the scanner. Defaults are 100 MiB and 300 MiB respectively; set
these **no higher than the daemon's corresponding limits**. Policy violations
produce `rejected`, keeping the revision quarantined. These checks cover the outer
ZIP directory, not every nested archive or embedded format; a clean engine result
still does not establish complete analysis of all possible embedded content.
For production, validate parser/scan limits and signature freshness against the
accepted document types and keep the daemon patched. Do not rely on a single
clean verdict as proof that a document is harmless.


### Background document scans

After upload, an administrator can `POST /api/v1/documents/{document_id}/versions/{version_id}/scan-job`
to enqueue scanning (202). Members can GET that same path to read job status. One
job exists per revision; repeated requests return it, while a failed job can be
explicitly requeued. Upload does not automatically enqueue yet. The synchronous
`/scan` endpoint remains available for manual use.

Once a personal storage account and private scanner are configured, run
`python -m suitsflow.worker --max-jobs 100` to drain up to 100 available jobs and exit.
The default is one job; a deployment supervisor must invoke the worker repeatedly.
No worker or live storage is started automatically by the application.

Workers claim jobs in short transactions with a 15-minute lease, then release the
transaction during storage and scanner I/O. Expired claims can be reclaimed;
claim tokens prevent stale workers from publishing. Processing is at least once:
a crash can cause another scan, but verdict, completion, and audit commit together.
Expected storage/scanner failures mark the job failed and require explicit retry.
Unexpected failures preserve the lease for recovery. Active administrator membership
is checked before I/O and again before publishing. Downloads still require clean
status. A completed job can represent either clean or rejected content; consult
the revision's content status. Migration 0007 adds jobs without changing verdicts;
downgrading removes job history.

The queue and worker are tested with local adapters. Personal AWS provisioning and
production worker supervision remain future deployment steps.


### Plain-text extraction

`GET /api/v1/documents/{document_id}/versions/{version_id}/text` returns JSON with
extracted text, character count, exact revision ID/number, source SHA-256, and
`plain-text-v1` extractor identity. Members and administrators can read it within
their tenant. The source must have a clean scan verdict; its stored bytes are
verified through the existing download adapter before decoding.

The plain-text parser accepts UTF-8 `text/plain`, optionally with a leading BOM.
It preserves whitespace and Unicode, rejects invalid encoding and ASCII controls
other than tab/newline/carriage return, and never silently truncates. Source size
is limited to 2 MiB and output to 1,000,000 Unicode code points. Uncleared files
return 409, unsupported formats 415, oversized extraction 413, and invalid text
422. PDF/DOCX parsing and saved artifacts are described below. OCR and indexing
remain future slices. The `/text` endpoint parses on demand without changing revision state.

Responses use JSON with `no-store` and `nosniff`. Extracted document text remains
untrusted input: consuming interfaces must render it as text, and future analysis
must keep it separate from application instructions.


### DOCX body extraction

The `/text` endpoint also accepts scanned-clean DOCX revisions and identifies the
parser as `docx-body-v1`. It returns main-document-body text in XML order, including
paragraph breaks, tabs, line breaks and table-cell paragraphs. This is not a visual
layout reconstruction: headers, footers, notes, comments, images, list numbering,
and formatting are not included. Tracked changes and alternate embedded content
are rejected until an explicit interpretation policy is implemented. PDF support is described below; OCR remains future work; saved artifacts are described below.

Limits are 2 MiB source, 2,000 ZIP entries, 16 MiB declared expanded archive,
4 MiB main document XML, 100,000 XML elements, depth 64 and 1,000,000 output code
points. DTDs/entities are disabled through defusedxml; relationships are never
resolved and archive entries are never written to disk. Invalid/unsupported DOCX
content returns 422; exceeded limits return 413. See the
[parser documentation](https://github.com/tiran/defusedxml) for XML protections.

### Seeing development progress

With Docker running, `docker compose up -d --build api` starts the current API.
Open http://127.0.0.1:8000/docs for the interactive endpoint catalog. This is a
backend developer interface, not the planned product dashboard. Authenticated
operations require configured local development identity; the explorer does not
bypass authorization or provide demo document storage.

[GitHub Actions](https://github.com/AvulaVineeth/suitsflow/actions) shows tested
commits. `docs/development-status.md` records completed features and next work.
The React document-library and review UI has not been implemented yet.


### PDF text extraction

The `/text` endpoint now accepts scanned-clean PDFs and reports `pdf-text-v1`.
It extracts the existing text layer in page order with a newline between pages.
It does not perform OCR, reconstruct layout or guarantee semantic reading order.
Encrypted, malformed and wholly textless PDFs return 422. Mixed image/text pages
may produce incomplete text; image content is never interpreted in this slice.

PDF parsing requires Linux (including the supplied Docker image). Native Windows
returns 503. Each extraction runs in a separate child with a 512 MiB address-space
limit, 10-second CPU limit, 15-second parent timeout and two concurrent children
per API process. The child cannot create regular files through its resource limit;
this is resource containment, not a complete security sandbox. Deployment still
needs container isolation and aggregate CPU/memory limits.

Limits are 2 MiB input, 100 pages, 8 MiB accumulated decoded page content streams
and 1,000,000 output code points. Decompression happens inside the bounded child,
not the API process. Resource excess returns 413; unavailable capacity returns 503.
No partial text is returned on failure. Parser stderr is discarded to keep source
content out of application logs. Linux worker behavior is exercised in CI and in
the local Docker image. The PDF parser's [text extraction documentation](https://pypdf.readthedocs.io/en/stable/user/extract-text.html)
describes text-layer and reading-order limitations.


### Saved extraction artifacts

Administrators can `POST /api/v1/documents/{document_id}/versions/{version_id}/extraction`
to save the current parser's result. It returns 200 for both creation and repeat
requests. Members and administrators can GET the same URL to read the saved private text object without rerunning the parser. A missing result returns 404; uncleared source content returns 409.
Responses include the artifact ID, source SHA-256, extracted-text SHA-256, parser
identity and creation time, alongside text and revision provenance.

Migration 0008 adds immutable artifact metadata rows, unique per tenant/revision/parser.
Extracted UTF-8 text is stored in private object storage, consistent with the data
architecture. PostgreSQL stores its exact object reference, size and checksums.
A composite foreign key requires the source checksum to match the actual revision.
Artifact metadata and audit commit atomically. Repeated saves reuse the record; concurrent
first saves may repeat parsing but converge to one record and one audit event.
Parser I/O holds no revision lock. Publication rechecks clean status and current
administrator membership before committing. GET checks tenant membership and clean status, then verifies the saved object
length and SHA-256 before returning text.

Artifact metadata cannot be updated, deleted or truncated through ordinary SQL: retention
and privileged maintenance require a separately designed process. A migration
downgrade drops this artifact history. Extractor changes require a new version
identifier and an updated database constraint; old artifacts remain reproducible
references. The source and text hashes establish byte identity, not semantic
correctness, completeness or safety. Text remains untrusted input.

The direct save endpoint is synchronous. Queued processing is available through
the extraction-job endpoints below; the document-library UI remains future work. See [the learning walkthrough](docs/learning-extraction-pipeline.md)
for the engineering reasoning and code map.

Object storage writes and database commits are not one distributed transaction.
A failed commit, revoked permission or concurrent loser can leave an unreferenced
private artifact object. Reconciliation is still pending; never delete an object
on an uncertain commit result. All storage behavior in this slice is tested with
local in-memory adapters and the existing mocked S3 tests, not a live AWS account.


### Queued extraction processing

Administrators can POST `/api/v1/documents/{document_id}/versions/{version_id}/extraction-job`
to queue a clean revision (202); members can GET the same path to inspect status.
The response includes `pending`, `running`, `completed` or `failed`, attempt count,
parser identity and the saved artifact's `result_id` on completion. Enqueue performs
no object-storage or parser I/O. Each tenant/revision/parser has one durable job.
Repeated enqueue returns that job; failed jobs can be explicitly requeued.

Once the personal storage account is configured, run
`python -m suitsflow.worker --queue extractions --max-jobs 100` to process up to 100
available jobs. The default queue remains `scans`. Extraction workers do not need
scanner configuration, but revisions must already be clean. No worker is launched
automatically; a deployment supervisor must invoke it. Scanning does not yet
automatically enqueue extraction.

Workers claim with `FOR UPDATE SKIP LOCKED` and a 15-minute lease. A crashed worker's
expired claim can be reclaimed. Claim tokens fence old workers: artifact metadata,
job completion and audit events commit together only while the worker owns a valid
claim. Existing artifacts are reused. A composite result foreign key prevents a
completed job from pointing to another tenant/revision/parser's artifact.

Expected failures mark the job failed; unexpected failures leave its lease for
recovery after the session rolls back. Current administrator membership and clean
source status are checked before publication. Processing is at least once, not
exactly once: failed or obsolete workers can leave private orphan objects for later
reconciliation. A completed job is durable processing history; reading its artifact
still checks current permissions, source state and object integrity.
Migration 0009 adds job state; downgrading removes jobs but preserves saved artifacts.
