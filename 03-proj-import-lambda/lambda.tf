import {
  to = aws_lambda_function.this
  id = "manually-created-lambda"
}

data "archive_file" "lambda_code" {
  type        = "zip"
  source_file = "${path.root}/build/index.mjs"
  output_path = "${path.root}/lambda.zip"
}

resource "aws_lambda_function" "this" {
  # checkov:skip=CKV_AWS_117:This public example intentionally has no VPC networking dependencies.
  # checkov:skip=CKV_AWS_116:This disposable example does not require an external DLQ target.
  # checkov:skip=CKV_AWS_272:Code signing setup is outside this Lambda import demonstration.
  description                    = "A starter AWS Lambda function."
  filename                       = "lambda.zip"
  function_name                  = "manually-created-lambda"
  handler                        = "index.handler"
  role                           = aws_iam_role.lambda_execution_role.arn
  runtime                        = "nodejs18.x"
  source_code_hash               = data.archive_file.lambda_code.output_base64sha256
  reserved_concurrent_executions = 10

  tracing_config {
    mode = "Active"
  }

  tags = {
    "lambda-console:blueprint" = "hello-world"
  }

  logging_config {
    log_format = "Text"
    log_group  = aws_cloudwatch_log_group.lambda.name
  }
}

resource "aws_lambda_function_url" "this" {
  # checkov:skip=CKV_AWS_258:The example intentionally demonstrates an unauthenticated public function URL.
  function_name      = aws_lambda_function.this.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "function_url_invoke_function" {
  # checkov:skip=CKV_AWS_301:The permission is intentionally used for public function URL invocation.
  statement_id  = "FunctionURLAllowPublicAccessInvokeFunction"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "*"
}