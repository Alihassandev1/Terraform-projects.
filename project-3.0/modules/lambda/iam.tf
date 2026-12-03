data "aws_caller_identity" "current" {}

resource "aws_iam_role" "execution" {
  name = "${var.project_name}-lambda-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

# Least privilege:
# - read only originals in uploads/
# - write only generated images in processed/
# - write logs only to this function's log group
resource "aws_iam_role_policy" "execution" {
  name = "${var.project_name}-lambda-runtime"
  role = aws_iam_role.execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadOriginalImages"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "${var.image_bucket_arn}/uploads/*"
      },
      {
        Sid      = "WriteProcessedImages"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${var.image_bucket_arn}/processed/*"
      },
      {
        Sid    = "WriteLambdaLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.lambda.arn}:*"
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.project_name}-image-processor"
  retention_in_days = var.log_retention_days

  tags = var.tags
}
