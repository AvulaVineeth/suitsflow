# Personal AWS foundation

Target account: `690816807114` (user-provided name `vineeth_root`). Region:
`us-east-1`. Orchestrator: ECS on Fargate, not Kubernetes. Start with five users
and minimize fixed monthly costs. An account name does not identify whether the
logged-in principal is root; the wrapper verifies its ARN separately.

## Prepared versus deployed

These Terraform configurations are not deployed. Validation and tests must use
`init -backend=false`, `validate`, and mock providers; they need no AWS login.
No cloud resources are created by those checks.

| Stack | Resources | Billing boundary |
|---|---|---|
| bootstrap | Private, encrypted, versioned Terraform state bucket | S3 storage and requests |
| foundation | Private versioned document bucket, ECR repository, empty ECS cluster | Storage/requests; no running container compute |
| future runtime | ECS services/workers, networking, RDS, HTTPS, identity, logs | Requires a separate itemized cost review |

No ECS services/tasks, NAT gateway, ALB, RDS, EKS, paid tracing or custom KMS key
are provisioned by this stage. An empty ECS cluster has no ECS orchestration fee.
This is not a zero-cost guarantee: uploaded objects/images, requests, applicable
scanning and retained versions can incur charges. Terraform includes a $25 monthly
account-wide cost budget, with actual alerts above 50%, 80% and 100%, plus a forecast
alert above 100%. Account-wide coverage includes unrelated personal-account usage
and avoids gaps from untagged resources. Alerts are not active until deployment.
Budgets notify, not enforce a hard spending cap.

Set `budget_email` in ignored `infra/foundation/personal.auto.tfvars` before planning
the foundation. This machine's file has been prepared with the user's chosen email;
the address is not committed. It will also be stored in private Terraform state.

Document and state versions are retained. We do not expire authoritative files
automatically. ECR expires only untagged images after 14 days; tagged releases are
kept for rollback. Review retained storage periodically.

## Personal sign-in (PowerShell 7)

The project helper never reads or updates `%USERPROFILE%/.aws/config` or its
credentials file. Only its child processes receive project-specific AWS settings.
It removes inherited AWS credential, endpoint and role variables by name, disables
instance-metadata credential discovery, and points login caches/configuration to
the ignored `.local/aws` directory. Your parent shell and company profile remain
unchanged. Do not bypass the helper with a bare `aws` or Terraform plan/apply.

1. Sign into the personal AWS console and verify account `690816807114`. Use a
   non-root IAM identity for development. If you only have root access, use it to
   bootstrap a separate console-enabled IAM development user and enable MFA, then
   sign out of root. Do not create long-lived access keys for this workflow.
2. That identity needs AWS's `SignInLocalDevelopmentAccess` managed policy for
   browser-based CLI login, plus project provisioning permissions. The supplied
   [provisioner policy](bootstrap/provisioner-policy.json) is scoped to this first
   stage's resources. It is a proposed provisioning policy, not an application
   runtime policy, and is not yet verified against a real account. Review and
   attach it using your personal account administrator. It does not grant
   permission to create arbitrary IAM roles, launch tasks, or operate RDS.
3. From the repository root:

   ```powershell
   ./scripts/Invoke-SuitsFlowAws.ps1 -Action Setup
   ./scripts/Invoke-SuitsFlowAws.ps1 -Action Login
   ./scripts/Invoke-SuitsFlowAws.ps1 -Action Identity
   ```

   Choose the **personal non-root identity** in the browser, never the company
   session. Identity must return account `690816807114`; root and other accounts
   are rejected before Terraform runs. Do not paste credentials or authorization
   codes into chat. AWS CLI 2.32.0+ is required; the inspected installation is
   2.32.23. [AWS login documentation](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sign-in.html).

The `suitsflow-login` profile holds the temporary browser login. The
`suitsflow-personal` profile uses AWS CLI's documented process-credentials bridge
so Terraform and SDK versions need not implement browser-login credentials
directly. Credential output flows to the consuming tool, not the terminal.
Never run `export-credentials` manually to share its output.

`.local` is excluded from Git and Docker build context. Treat it as sensitive
local data. These settings are not exported to your normal shell or other projects;
profile selection is explicit, while IAM policies enforce resource access.

## Terraform workflow after identity is verified

Terraform is installed locally under `.local/tools/terraform.exe` for this machine.
CI pins its version and provider lockfiles are committed. The wrapper supports
initialization and saved plans, not apply or destroy:

```powershell
./scripts/Invoke-SuitsFlowAws.ps1 -Action Init -Stack bootstrap
./scripts/Invoke-SuitsFlowAws.ps1 -Action Plan -Stack bootstrap
```

Review the concrete plan and billing scope before applying it. The foundation
backend cannot initialize until the bootstrap state bucket exists. After that:

```powershell
./scripts/Invoke-SuitsFlowAws.ps1 -Action Init -Stack foundation
./scripts/Invoke-SuitsFlowAws.ps1 -Action Plan -Stack foundation
```

Both providers and the S3 backend allow only account `690816807114`. The backend
uses native S3 locking (`use_lockfile = true`) rather than a DynamoDB table.
Bootstrap initially keeps local state: back it up privately, then migrate it to a
separate remote key after bucket creation. Never put state or saved plans in Git.
Bucket/repository deletion is guarded by Terraform `prevent_destroy` and disabled
forced deletion; these are tooling safeguards, not IAM-wide deletion protection.

Offline initialization records `backend=false`; when switching that same working
directory to live initialization, Terraform may request `init -reconfigure`.
Do not mix backend state directories or migrate state without reviewing the target.

## ECS runtime next

Build immutable images in ECR and deploy API and processing separately. Start with
one API task and bounded processing concurrency; ClamAV memory requirements need
measurement. Add a small private PostgreSQL database and production sign-in before
real users. Compare NAT/endpoint networking costs explicitly. One API task and
Single-AZ database are pilot availability tradeoffs, not a high-availability claim.
GitHub deployments should use repository/environment-scoped OIDC roles, and ECS
tasks should use their own least-privilege roles, not this provisioning identity.

No application S3 configuration or live storage validation has been performed yet.


## Local validation issue

Terraform 1.17.2 and AWS provider 6.74.0 are pinned in CI/lockfiles. The inspected
Windows environment fails TLS verification for Terraform's local provider RPC
connection (`certificate signed by unknown authority`). No certificate validation
was disabled. Offline validation runs in the official Linux Terraform container
with only `infra/` mounted, no AWS credentials, and mock-provider tests. Resolve the
Windows provider trust problem before using this machine for live plans; a passed
Linux mock test does not mean Windows live planning has been verified.
