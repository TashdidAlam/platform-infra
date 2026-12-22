variable "region" {
  type    = string
  default = "us-east-1"
}

variable "project" {
  type    = string
  default = "aws-ai-platform"
}

variable "app_name" {
  description = "Prefix of the ECS services, task definitions, tables and task roles."
  type        = string
  default     = "orders"
}

variable "github_subjects" {
  description = "Start of the OIDC subject for each repo, including the owner and repo IDs."
  type = object({
    app   = string
    infra = string
  })
  default = {
    app   = "repo:TashdidAlam@130019268/platform-app@1507467370"
    infra = "repo:TashdidAlam@130019268/platform-infra@1507467495"
  }
}
