variable "name" {
  type = string
}

resource "aws_dynamodb_table" "this" {
  #checkov:skip=CKV_AWS_119:The default AWS owned key is enough for test data
  #checkov:skip=CKV_AWS_28:Test data only; the table is destroyed after every session
  name         = var.name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

output "name" {
  value = aws_dynamodb_table.this.name
}

output "arn" {
  value = aws_dynamodb_table.this.arn
}
