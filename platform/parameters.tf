# The app pipeline reads these names, so nothing is hard-coded in platform-app.
locals {
  parameters = merge([
    for name in keys(var.environments) : {
      "${name}/cluster" = aws_ecs_cluster.this.name
      "${name}/service" = module.service[name].service_name
      "${name}/url"     = module.alb.urls[name]
    }
  ]...)
}

resource "aws_ssm_parameter" "this" {
  #checkov:skip=CKV2_AWS_34:Names and public URLs are not secrets
  for_each = local.parameters

  # AWS reserves parameter names that start with "aws", so the project name cannot be used.
  name  = "/platform/${each.key}"
  type  = "String"
  value = each.value
}
