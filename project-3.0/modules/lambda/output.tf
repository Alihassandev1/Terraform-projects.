# Outputs for the lambda module.
# (This file previously contained a duplicate copy of the resources
#  declared in lambda.tf, which broke `terraform validate`.)
output "function_arn" {
  value = aws_lambda_function.image_processor.arn
}