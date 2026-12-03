output "function_name" {
  description = "Name of the image processor Lambda function"
  value       = aws_lambda_function.image_processor.function_name
}

output "function_arn" {
  description = "ARN used by the S3 bucket notification"
  value       = aws_lambda_function.image_processor.arn
}

output "execution_role_arn" {
  description = "Lambda execution role ARN"
  value       = aws_iam_role.execution.arn
}

output "log_group_name" {
  description = "CloudWatch log group for the image processor"
  value       = aws_cloudwatch_log_group.lambda.name
}
