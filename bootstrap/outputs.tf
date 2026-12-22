output "state_bucket" {
  value = aws_s3_bucket.state.id
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "github_role_arns" {
  value = { for name, role in aws_iam_role.github : name => role.arn }
}

output "task_boundary_arn" {
  value = aws_iam_policy.task_boundary.arn
}
