data "aws_secretsmanager_secret" "lambda_api_key" {
  name = "image/lambda/api-key"
}

# The Lambda function reads the actual secret value (secret_string),
# which only the version data source exposes.
data "aws_secretsmanager_secret_version" "lambda_api_key" {
  secret_id = data.aws_secretsmanager_secret.lambda_api_key.id
}