data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  state_bucket  = "${var.project}-tfstate-${local.account_id}"
  ecr_repo      = "platform-app"
  boundary_name = "${var.project}-task-boundary"

  # Built from names, so that a plan shows every IAM policy in full.
  arn = {
    state_bucket  = "arn:aws:s3:::${local.state_bucket}"
    ecr_repo      = "arn:aws:ecr:${var.region}:${local.account_id}:repository/${local.ecr_repo}"
    task_boundary = "arn:aws:iam::${local.account_id}:policy/${local.boundary_name}"
    github_oidc   = "arn:aws:iam::${local.account_id}:oidc-provider/token.actions.githubusercontent.com"

    ecs        = "arn:aws:ecs:${var.region}:${local.account_id}"
    dynamodb   = "arn:aws:dynamodb:${var.region}:${local.account_id}"
    logs       = "arn:aws:logs:${var.region}:${local.account_id}"
    parameters = "arn:aws:ssm:${var.region}:${local.account_id}:parameter/${var.project}"
    task_roles = "arn:aws:iam::${local.account_id}:role/${var.project}/tasks"
  }

  environments = toset(["staging", "production"])
}
