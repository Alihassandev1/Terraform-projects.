# Lambda runs the application image already published to ECR.
resource "aws_lambda_function" "image_processor" {
  function_name = "${var.project_name}-image-processor"
  role          = aws_iam_role.execution.arn

  package_type = "Image"
  image_uri    = var.lambda_image

  architectures = [var.architecture]
  memory_size   = var.memory_size
  timeout       = var.timeout
  publish       = true

  environment {
    variables = {
      BACKEND_URL   = var.backend_url
      LAMBDA_API_KEY = local.lambda_api_key
      NOTIFY_MODE   = "api"
      MAX_WIDTH     = tostring(var.max_width)
      JPEG_QUALITY  = tostring(var.jpeg_quality)
    }
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-image-processor"
  })

  depends_on = [
    aws_iam_role_policy.execution,
    aws_cloudwatch_log_group.lambda
  ]
}

resource "aws_s3_bucket_notification" "image_uploads" {
  bucket = var.bucket_name

  lambda_function {
    lambda_function_arn = aws_lambda_function.image_processor.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }

}

# S3 can invoke this function only for the configured image bucket.
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowImageBucketInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.image_processor.function_name
  principal     = "s3.amazonaws.com"

  source_arn     = var.image_bucket_arn
  source_account = data.aws_caller_identity.current.account_id
}