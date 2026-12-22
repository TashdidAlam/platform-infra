data "aws_caller_identity" "current" {}

# The bootstrap layer owns these; the names are the contract between the layers.
locals {
  account_id    = data.aws_caller_identity.current.account_id
  boundary_arn  = "arn:aws:iam::${local.account_id}:policy/${var.project}-task-boundary"
  ecr_repo_name = "platform-app"
  ecr_repository = {
    arn = "arn:aws:ecr:${var.region}:${local.account_id}:repository/${local.ecr_repo_name}"
    url = "${local.account_id}.dkr.ecr.${var.region}.amazonaws.com/${local.ecr_repo_name}"
  }
}

module "network" {
  source = "../modules/network"

  name               = var.project
  region             = var.region
  availability_zones = ["${var.region}a", "${var.region}b"]
}

module "alb" {
  source = "../modules/alb"

  name       = var.project
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids
  app_port   = var.app_port
  listeners  = { for name, env in var.environments : name => env.public_port }
}

resource "aws_ecs_cluster" "this" {
  #checkov:skip=CKV_AWS_65:Container Insights costs extra; logs and load balancer metrics are enough
  name = var.project
}

module "orders_table" {
  source   = "../modules/dynamodb"
  for_each = var.environments

  name = "${var.app_name}-${each.key}"
  index = {
    name          = "by_date"
    partition_key = "kind"
    sort_key      = "created_at"
  }
}

module "products_table" {
  source   = "../modules/dynamodb"
  for_each = var.environments

  name = "${var.app_name}-${each.key}-products"
}

module "service" {
  source   = "../modules/ecs-service"
  for_each = var.environments

  name                     = "${var.app_name}-${each.key}"
  project                  = var.project
  environment              = each.key
  region                   = var.region
  cluster_arn              = aws_ecs_cluster.this.arn
  vpc_id                   = module.network.vpc_id
  subnet_ids               = module.network.subnet_ids
  alb_security_group_id    = module.alb.security_group_id
  target_group_arn         = module.alb.target_group_arns[each.key]
  app_port                 = var.app_port
  ecr_repository           = local.ecr_repository
  orders_table             = module.orders_table[each.key]
  products_table           = module.products_table[each.key]
  chaos_enabled            = each.value.chaos_enabled
  permissions_boundary_arn = local.boundary_arn
}
