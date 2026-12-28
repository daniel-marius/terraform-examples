import {
  to = aws_cloudwatch_log_group.lambda
  id = "/aws/lambda/manually-created-lambda"
}

resource "aws_cloudwatch_log_group" "lambda" {
  # checkov:skip=CKV_AWS_158:Customer-managed KMS encryption requires an account-specific key and added cost.
  name              = "/aws/lambda/manually-created-lambda"
  retention_in_days = 365
}