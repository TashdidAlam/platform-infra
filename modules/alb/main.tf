variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "app_port" {
  type = number
}

variable "listeners" {
  description = "Public port of the load balancer for each environment."
  type        = map(number)
}

resource "aws_security_group" "this" {
  name        = "${var.name}-alb"
  description = "Load balancer"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name}-alb" }
}

resource "aws_vpc_security_group_ingress_rule" "public" {
  #checkov:skip=CKV_AWS_260:The app is public, and HTTPS needs a domain first
  for_each = var.listeners

  security_group_id = aws_security_group.this.id
  description       = "Public access to ${each.key}"
  ip_protocol       = "tcp"
  from_port         = each.value
  to_port           = each.value
  cidr_ipv4         = "0.0.0.0/0"

  tags = { Name = "${var.name}-${each.key}" }
}

resource "aws_lb" "this" {
  #checkov:skip=CKV_AWS_150:The layer is destroyed after every session
  #checkov:skip=CKV_AWS_91:Access logs would need another bucket
  #checkov:skip=CKV2_AWS_28:A web application firewall is outside the budget
  #checkov:skip=CKV2_AWS_20:HTTPS needs a domain and certificate, planned as an upgrade
  name                       = var.name
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.this.id]
  subnets                    = var.subnet_ids
  drop_invalid_header_fields = true
}

resource "aws_lb_target_group" "this" {
  #checkov:skip=CKV_AWS_378:Traffic between the load balancer and the tasks stays inside the VPC
  for_each = var.listeners

  name                 = "${var.name}-${each.key}"
  vpc_id               = var.vpc_id
  target_type          = "ip"
  protocol             = "HTTP"
  port                 = var.app_port
  deregistration_delay = 15

  health_check {
    path                = "/health"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = { Environment = each.key }
}

resource "aws_lb_listener" "this" {
  #checkov:skip=CKV_AWS_2:HTTPS needs a domain and certificate, planned as an upgrade
  #checkov:skip=CKV_AWS_103:HTTPS needs a domain and certificate, planned as an upgrade
  for_each = var.listeners

  load_balancer_arn = aws_lb.this.arn
  protocol          = "HTTP"
  port              = each.value

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.key].arn
  }

  tags = { Environment = each.key }
}

output "security_group_id" {
  value = aws_security_group.this.id
}

output "target_group_arns" {
  value      = { for name, group in aws_lb_target_group.this : name => group.arn }
  depends_on = [aws_lb_listener.this]
}

output "urls" {
  value = { for name, port in var.listeners : name => "http://${aws_lb.this.dns_name}${port == 80 ? "" : ":${port}"}" }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.this.id
  description       = "SSH for debugging"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"

  tags = { Name = "${var.name}-ssh" }
}
