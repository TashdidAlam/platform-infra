# platform-infra

Terraform for the AWS side of the platform: GitHub OIDC login, IAM roles, ECR, and an ECS Fargate environment that is created and destroyed per session.

The application and its security pipeline live in [platform-app](https://github.com/TashdidAlam/platform-app).

**Status:** in progress. The bootstrap layer is live; the ECS platform layer comes next.

## Layers

| Folder | What it holds | Lifetime |
|---|---|---|
| `bootstrap` | State bucket, ECR repository, GitHub OIDC provider and IAM roles | Stays on |
| `platform` | Network, load balancer, ECS services and DynamoDB (planned) | Created and destroyed per session |

GitHub Actions logs in to AWS through OIDC, so no AWS keys are stored in GitHub. Each role trusts one repository and one branch, environment or event. Roles that the pipeline creates must carry a permissions boundary.

## Run the bootstrap layer

It is applied from a laptop. Terraform reads its version from `.terraform-version`.

```sh
cd bootstrap
terraform init -backend-config="bucket=<state-bucket>"
terraform plan
```
