resource "aws_iam_role" "lambda_execution" {
  name = "${var.app_name}-lambda-execution"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy" "lambda_policy" {
  name = "${var.app_name}-lambda-policy"
  role = aws_iam_role.lambda_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = [
          aws_dynamodb_table.finance_tracker_data.arn,
          "${aws_dynamodb_table.finance_tracker_data.arn}/index/*",
          aws_dynamodb_table.currency_rates.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.receipts.arn}/*"
      }
    ]
  })
}

data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "../lambda"
  output_path = "lambda.zip"
}

resource "aws_lambda_function" "api_handler" {
  filename         = "lambda.zip"
  function_name    = "${var.app_name}-api-${var.environment}"
  role            = aws_iam_role.lambda_execution.arn
  handler         = "index.handler"
  runtime         = "nodejs18.x"
  timeout         = 30

  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.finance_tracker_data.name
      RATES_TABLE    = aws_dynamodb_table.currency_rates.name
      S3_BUCKET      = aws_s3_bucket.receipts.bucket
      ENVIRONMENT    = var.environment
    }
  }

  tags = local.common_tags
}

resource "aws_lambda_function" "currency_fetcher" {
  filename         = "lambda.zip"
  function_name    = "${var.app_name}-currency-fetcher-${var.environment}"
  role            = aws_iam_role.lambda_execution.arn
  handler         = "currency-fetcher.handler"
  runtime         = "nodejs18.x"
  timeout         = 60

  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      RATES_TABLE = aws_dynamodb_table.currency_rates.name
      ENVIRONMENT = var.environment
    }
  }

  tags = local.common_tags
}

resource "aws_cloudwatch_event_rule" "currency_schedule" {
  name                = "${var.app_name}-currency-schedule"
  description         = "Trigger currency fetcher every hour"
  schedule_expression = "rate(1 hour)"

  tags = local.common_tags
}

resource "aws_cloudwatch_event_target" "currency_target" {
  rule      = aws_cloudwatch_event_rule.currency_schedule.name
  target_id = "CurrencyFetcherTarget"
  arn       = aws_lambda_function.currency_fetcher.arn
}

resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.currency_fetcher.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.currency_schedule.arn
}