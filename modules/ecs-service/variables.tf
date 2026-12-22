variable "name" {
  description = "Name of the service, the task definition family and the role prefix."
  type        = string
}

variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

variable "cluster_arn" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "app_port" {
  type = number
}

variable "ecr_repository" {
  type = object({
    arn = string
    url = string
  })
}

variable "orders_table" {
  type = object({
    arn  = string
    name = string
  })
}

variable "products_table" {
  type = object({
    arn  = string
    name = string
  })
}

variable "chaos_enabled" {
  type    = bool
  default = false
}

variable "permissions_boundary_arn" {
  type = string
}
