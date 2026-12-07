# Deployment Architecture

## Environments

Local development uses Docker Compose for the API, PostgreSQL, Redis, object-storage emulator where useful, and supporting services. Configuration is environment-specific; secrets are never committed.

## AWS target

| Service | Responsibility |
|---|---|
| API Gateway | Public API entry and request controls |
| ECS/Fargate | FastAPI, agent, and MCP services |
| Lambda and queue | Asynchronous document processing and event work |
| S3 | Original documents and extracted artifacts |
| Aurora PostgreSQL | Transactional system of record |
| Redis | Cache and short-lived coordination |
| Bedrock | Claude model inference |
| Secrets Manager, IAM | Secrets and least-privilege access |
| CloudWatch | Infrastructure logs, metrics, alarms |

Terraform provisions environment-scoped infrastructure. CI validates formatting, types, unit/integration/evaluation suites, builds immutable container images, and promotes only approved artifacts.

## Initial implementation

Containerize the API and run the full vertical slice locally. Add Terraform and AWS deployment only after the local security, data, and agent contracts are covered by automated tests.


## Personal pilot decision (November 27, 2026)

Use the dedicated project account in us-east-1, isolated from workstation/company defaults.
ECS Fargate is selected; Kubernetes/EKS is not required. Start with approximately
five users and minimize fixed costs. Terraform provisioning is staged:

1. State bucket, private document bucket, ECR and an empty ECS cluster.
2. Runtime infrastructure only after an itemized plan: one API task, bounded
   workers, a small RDS PostgreSQL instance, HTTPS and production identity.
3. Increase replicas, database availability and worker capacity based on workload.

Aurora, Redis, extra gateways and Kubernetes remain deferred. Single-replica and
Single-AZ pilot choices trade availability for cost. No live infrastructure has
been provisioned. [Setup and boundaries](../../infra/README.md).
