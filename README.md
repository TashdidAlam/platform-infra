# platform-infra

Terraform for the AWS side of the platform: GitHub OIDC login, IAM roles, ECR, and an ECS Fargate environment that is created and destroyed per session.

The application and its security pipeline live in [platform-app](https://github.com/TashdidAlam/platform-app).

**Status:** the bootstrap layer is live. The platform layer is applied and destroyed from GitHub Actions.

Diagrams of the whole project are in [docs/architecture-icons.drawio](docs/architecture-icons.drawio) (icons) and [docs/architecture.drawio](docs/architecture.drawio) (text boxes, with more detail). Open the files in [draw.io](https://app.diagrams.net).

## Layers

| Folder | What it holds | Lifetime |
|---|---|---|
| `bootstrap` | State bucket, ECR repository, GitHub OIDC provider and IAM roles | Stays on |
| `platform` | Network, load balancer, ECS services and DynamoDB | Created and destroyed per session |

GitHub Actions logs in to AWS through OIDC, so no AWS keys are stored in GitHub. Each role trusts one repository and one branch, environment or event. Roles that the pipeline creates must carry a permissions boundary.

## Pipeline

| Workflow | Runs on | What it does |
|---|---|---|
| PR checks | Pull request | Format, validate, Checkov, `terraform plan` with a read-only role, and our own rules in `policies` |
| Apply platform | Merge to `main`, or by hand | Plans again, tests the plan, and applies it after approval |
| Destroy platform | By hand | Removes the platform layer after approval; the bootstrap layer stays |

Our rules are written in Rego and run with Conftest: every resource is tagged, no NAT gateway, and no SSH or RDP port open to the internet.

New services start with 0 tasks. The pipeline in `platform-app` sets the image and the task count.

## Run the bootstrap layer

It is applied from a laptop. Terraform reads its version from `.terraform-version`.

```sh
cd bootstrap
terraform init -backend-config="bucket=<state-bucket>"
terraform plan
```

## Blocked on purpose

[Pull request 5](https://github.com/TashdidAlam/platform-infra/pull/5) opens SSH to the internet. Checkov and our own policy both stop it.
