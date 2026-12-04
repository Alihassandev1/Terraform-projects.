# ---------- CloudWatch log group ----------
# Referenced by roles.tf (log-write policy) and lambda.tf (depends_on).
# Uses the standard Lambda log-group name so retention applies to the
# logs the service writes for this function.
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.project_name}-image-processor"
  retention_in_days = var.log_retention_days
}
