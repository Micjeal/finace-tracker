resource "aws_dynamodb_table" "finance_tracker_data" {
  name           = "${var.app_name}-data-${var.environment}"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PK"
  range_key      = "SK"

  attribute {
    name = "PK"
    type = "S"
  }

  attribute {
    name = "SK"
    type = "S"
  }

  attribute {
    name = "GSI1PK"
    type = "S"
  }

  attribute {
    name = "GSI1SK"
    type = "S"
  }

  global_secondary_index {
    name     = "GSI1"
    hash_key = "GSI1PK"
    range_key = "GSI1SK"
  }

  tags = local.common_tags
}

resource "aws_dynamodb_table" "currency_rates" {
  name           = "${var.app_name}-rates-${var.environment}"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "currency_pair"

  attribute {
    name = "currency_pair"
    type = "S"
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  tags = local.common_tags
}