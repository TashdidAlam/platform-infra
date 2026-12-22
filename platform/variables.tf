variable "region" {
  type    = string
  default = "us-east-1"
}

variable "project" {
  type    = string
  default = "aws-ai-platform"
}

variable "app_name" {
  type    = string
  default = "orders"
}

variable "app_port" {
  type    = number
  default = 8000
}

variable "environments" {
  type = map(object({
    public_port   = number
    chaos_enabled = bool
  }))
  default = {
    production = { public_port = 80, chaos_enabled = false }
    staging    = { public_port = 8080, chaos_enabled = true }
  }
}
