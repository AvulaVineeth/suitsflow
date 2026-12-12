# SuitsFlow

SuitsFlow is a contract document library and AI review prototype. It preserves the history of each contract revision, keeps uploaded files quarantined until they pass scanning, and checks that AI findings quote the saved source text exactly.

## Try the document library

![SuitsFlow sample preview showing the document library, revision processing status, and saved contract text](docs/assets/document-library-demo.gif)

Use Node.js 24. From the repository root:

```sh
cd frontend
npm ci
npm run dev
```

Open [the local preview](http://127.0.0.1:5173). Choose a sample document, inspect its revisions and processing status, then select **Read saved text** on a cleared revision. The preview uses bundled fixtures and runs without credentials or a backend. [Frontend setup and API mode](frontend/README.md)

## Try the LangGraph review

With Python 3.11+ and uv, run this from the repository root:

```sh
uv run --locked python examples/review/demo.py
```

The demo runs the actual review graph on a [synthetic contract](examples/review/sample-contract.txt)
with scripted model replies. The graph accepts a finding quoting the **30-day**
notice clause, then rejects a second response that changes it to **90 days** at
the same offsets. No AWS credentials, model API key, or database are required.
[How the graph validates evidence](docs/learning-review-graph.md)

## How it works

```mermaid
flowchart LR
    UI[React document library] --> API[FastAPI document API]
    API --> DB[(PostgreSQL metadata and audit)]
    API --> Storage[(Private object storage)]
    DB --> Jobs[Scan and extraction workers]
    Jobs --> Storage
    Jobs --> Text[Saved text with revision provenance]
    Text --> Review[Internal LangGraph review]
    Review --> Check[Source quote and access checks]
```

- **Tenant isolation.** The API checks membership and role. Database constraints tie documents, revisions, and processing results to their tenant.
- **Document provenance.** Each revision records its expected size and checksum. Downloads and extraction respect the scan verdict, and extracted text points back to the exact revision and source checksum.
- **AI output validation.** The internal LangGraph workflow checks access, calls an injected model, validates quote offsets against saved text, and rechecks access before returning findings. Exact quotations establish evidence provenance. Whether the model interpreted the clause correctly is a separate evaluation question. [Review workflow walkthrough](docs/learning-review-graph.md)

## Project status

| Area | Available today | Next |
| --- | --- | --- |
| Document library | Sample preview and local API mode for browsing, registration, and supported processing actions | File upload UI and production sign-in |
| Processing | Scan and extraction queues, saved TXT/DOCX/PDF text, tenant audit history | Worker supervision and orphan object reconciliation |
| AI review | Internal LangGraph workflow tested with fake models | Durable review results, API/UI integration, real-model evaluation |
| AWS | Terraform foundation deployed with private S3, ECR, an empty ECS cluster, and budget alerts | Runtime access tests, ECS workloads, PostgreSQL, and HTTPS |

[Local development and API reference](docs/local-development.md) · [Architecture](docs/architecture/README.md) · [Development status](docs/development-status.md) · [GitHub Actions](https://github.com/AvulaVineeth/suitsflow/actions)
