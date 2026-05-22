# aws-platform-self-service-hub

[![CI](https://github.com/MujahidAbdul/aws-platform-self-service-hub/actions/workflows/ci.yml/badge.svg)](https://github.com/MujahidAbdul/aws-platform-self-service-hub/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5-purple.svg)](https://terraform.io)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-yellow.svg)](https://conventionalcommits.org)

Self-service AWS infrastructure provisioning — template-driven, GitHub Actions-dispatched, multi-environment.

Engineers provision infrastructure by filling in a form in the GitHub Actions UI. No CLI access, no Terraform knowledge, no waiting for a platform ticket. Select a template, pick an environment, click Run.

---

## How it works

```
Developer clicks "Run workflow" in GitHub Actions UI
         │
         ▼
  self-service.yml   ← single entry point, validates inputs
         │
         ▼
  Routes to template workflow (network / compute / compute-db / container)
         │
         ├── validate (fmt + validate, no AWS creds)
         │
         └── deploy job (OIDC auth → init → plan → apply)
                  │
                  └── GitHub environment protection rules enforce approvals
```

Each template is a self-contained Terraform root module with per-environment variable files. The workflow handles backend config, AWS authentication via OIDC, and produces a deployment summary in the Actions UI.

---

## Templates

| Template | What it provisions | Status |
|----------|-------------------|--------|
| [`network`](templates/network/) | VPC, public/private subnets, NAT gateway, route tables | Stable |
| [`compute`](templates/compute/) | ECS Fargate cluster, ALB, autoscaling, CloudWatch logs | Stable |
| [`compute-db`](templates/compute-db/) | Compute stack + RDS instance, Secrets Manager, parameter group | Scaffolded |
| [`container`](templates/container/) | EKS cluster, managed node groups, OIDC/IRSA | Scaffolded |

**Stable** — fully implemented, tested, production-ready.
**Scaffolded** — structure and pipeline in place; Terraform resources to be added.

---

## Quick start

### 1. Fork or clone this repository

```bash
git clone https://github.com/MujahidAbdul/aws-platform-self-service-hub.git
cd aws-platform-self-service-hub
```

### 2. Create GitHub environments

Create three environments in **Settings → Environments**: `dev`, `staging`, `prod`.

For `prod`, add required reviewers so every apply needs explicit approval.

### 3. Add secrets to each environment

| Secret | Description |
|--------|-------------|
| `AWS_DEPLOY_ROLE_ARN` | IAM role ARN to assume via OIDC for Terraform operations |

### 4. Update backend config

Edit the `*.tfbackend` files under `templates/<name>/environments/<env>/` with your S3 bucket, DynamoDB table, and state key paths.

### 5. Provision infrastructure

Go to **Actions → Self-Service Infrastructure → Run workflow**, fill in the form, click **Run workflow**.

---

## Provisioning walkthrough

### Provision a network (VPC) in dev

1. Actions → **Self-Service Infrastructure** → Run workflow
2. Fill in:
   - **template:** `network`
   - **environment:** `dev`
   - **action:** `plan`
3. Review the plan output in the Actions summary
4. Re-run with **action:** `apply` to provision

### Deploy a containerised service in staging

1. First provision a `network` in staging if not already done
2. Copy the `vpc_id` and subnet IDs from the network outputs into `templates/compute/environments/staging/staging.tfvars`
3. Actions → **Self-Service Infrastructure** → Run workflow
4. Fill in: template=`compute`, environment=`staging`, action=`plan`
5. Review, then apply

---

## Template directory structure

Every template follows the same layout:

```
templates/<name>/
├── main.tf                          Terraform resources
├── variables.tf                     Input variable definitions
├── outputs.tf                       Output value definitions
├── versions.tf                      Provider and Terraform version pins
├── backend.tf                       S3 backend stub (configured at runtime)
├── environments/
│   ├── dev/
│   │   ├── dev.tfvars               Variable values for dev
│   │   └── dev.tfbackend            Backend config for dev
│   ├── staging/
│   │   ├── staging.tfvars
│   │   └── staging.tfbackend
│   └── prod/
│       ├── prod.tfvars
│       └── prod.tfbackend
└── .github/workflows/
    └── deploy.yml                   Per-template workflow_dispatch pipeline
```

The `deploy.yml` in each template is both callable from the dispatcher and runnable directly, so teams can trigger a specific template without going through the central dispatcher.

---

## AWS authentication (OIDC)

No long-lived credentials. Each GitHub environment assumes a dedicated IAM role via OIDC.

### IAM role trust policy

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<account-id>:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:<org>/aws-platform-self-service-hub:environment:<env>"
        },
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        }
      }
    }
  ]
}
```

Use separate roles per environment so a compromise in dev cannot affect prod state.

### Recommended permission boundary

Attach a permission boundary to each deploy role that restricts it to the services your templates use. This prevents privilege escalation even if the role policy is misconfigured.

---

## State management

Each template + environment pair uses a separate S3 state key:

```
s3://<bucket>/
├── network/
│   ├── dev/terraform.tfstate
│   ├── staging/terraform.tfstate
│   └── prod/terraform.tfstate
├── compute/
│   ├── dev/terraform.tfstate
│   └── ...
```

State locking uses a single DynamoDB table (`terraform-state-lock`). All backends are configured at runtime via `-backend-config` — no credentials or account IDs are committed to the repository.

---

## Repository structure

```
aws-platform-self-service-hub/
├── .github/
│   └── workflows/
│       ├── ci.yml                   Validates all templates on PR
│       └── self-service.yml         Central dispatcher — the user entry point
├── templates/
│   ├── network/                     VPC + subnets + NAT
│   ├── compute/                     ECS Fargate + ALB + autoscaling
│   ├── compute-db/                  Compute + RDS (scaffolded)
│   └── container/                   EKS cluster (scaffolded)
├── docs/
│   └── ...                          Per-template usage documentation
├── .pre-commit-config.yaml
├── CONTRIBUTING.md
└── LICENSE
```

---

## CI pipeline

On every PR touching `templates/` the CI workflow runs:

- **Terraform validate** — `init -backend=false` + `validate` across all templates
- **Terraform fmt check** — enforces consistent formatting
- **TFLint** — naming convention, required version, documented inputs/outputs
- **Checkov** — IaC security scanning (CKV_ rules for AWS resources)

No AWS credentials are required for CI — all checks run without a backend.

---

## Design principles

**Template, not module.** Each template is a complete deployable root module with its own backend, providers, and state. This trades reusability for simplicity — developers get exactly one thing to fill in and one button to push.

**Blast radius by design.** Separate state files, separate IAM roles, separate GitHub environments. A mis-applied destroy in dev cannot touch staging state.

**No Terraform knowledge required.** The only interface is the GitHub Actions form. Variable files are pre-filled with sensible defaults — developers override only what they need.

**Auditable by default.** Every deployment is a GitHub Actions run with a named actor, timestamp, inputs, and a summary. The audit trail is free.

**Environment promotion, not copy-paste.** The same template code deploys to dev, staging, and prod. Differences live in the `environments/<env>/` variable files only.

---

## Requirements

| Tool | Minimum version |
|------|----------------|
| Terraform | >= 1.5.0 |
| AWS Provider | >= 5.0.0 |
| GitHub Actions runner | ubuntu-latest |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add new templates.

## License

[MIT](LICENSE) © 2026 Mujahid Abdul
