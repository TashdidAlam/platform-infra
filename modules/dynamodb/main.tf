variable "name" {
  type = string
}

variable "index" {
  description = "Optional index that sorts items of one partition by a second attribute."
  type = object({
    name          = string
    partition_key = string
    sort_key      = string
  })
  default = null
}

resource "aws_dynamodb_table" "this" {
  #checkov:skip=CKV_AWS_119:The default AWS owned key is enough for test data
  #checkov:skip=CKV_AWS_28:Test data only; the table is destroyed after every session
  name         = var.name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  dynamic "attribute" {
    for_each = toset(concat(["id"], var.index == null ? [] : [var.index.partition_key, var.index.sort_key]))

    content {
      name = attribute.value
      type = "S"
    }
  }

  dynamic "global_secondary_index" {
    for_each = var.index == null ? [] : [var.index]

    content {
      name            = global_secondary_index.value.name
      projection_type = "ALL"

      key_schema {
        attribute_name = global_secondary_index.value.partition_key
        key_type       = "HASH"
      }

      key_schema {
        attribute_name = global_secondary_index.value.sort_key
        key_type       = "RANGE"
      }
    }
  }
}

output "name" {
  value = aws_dynamodb_table.this.name
}

output "arn" {
  value = aws_dynamodb_table.this.arn
}
