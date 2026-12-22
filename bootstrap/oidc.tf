resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  github_roles = {
    infra-plan            = "${var.github_subjects.infra}:pull_request"
    infra-apply           = "${var.github_subjects.infra}:environment:platform"
    app-build             = "${var.github_subjects.app}:ref:refs/heads/main"
    app-deploy-staging    = "${var.github_subjects.app}:environment:staging"
    app-deploy-production = "${var.github_subjects.app}:environment:production"
  }

  github_role_policies = {
    infra-plan            = data.aws_iam_policy_document.infra_plan.json
    infra-apply           = data.aws_iam_policy_document.infra_apply.json
    app-build             = data.aws_iam_policy_document.app_build.json
    app-deploy-staging    = data.aws_iam_policy_document.app_deploy["staging"].json
    app-deploy-production = data.aws_iam_policy_document.app_deploy["production"].json
  }
}

data "aws_iam_policy_document" "github_trust" {
  #checkov:skip=CKV_AWS_358:Checkov does not resolve each.value; every role trusts one exact subject
  for_each = local.github_roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.arn.github_oidc]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "github" {
  for_each = local.github_roles

  name               = "${var.project}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.github_trust[each.key].json

  depends_on = [aws_iam_openid_connect_provider.github]
}

resource "aws_iam_policy" "github" {
  for_each = local.github_role_policies

  name   = "${var.project}-${each.key}"
  policy = each.value
}

resource "aws_iam_role_policy_attachment" "github" {
  for_each = local.github_roles

  role       = aws_iam_role.github[each.key].name
  policy_arn = aws_iam_policy.github[each.key].arn
}
