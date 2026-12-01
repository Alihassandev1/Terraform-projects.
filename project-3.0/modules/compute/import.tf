data "aws_secretsmanager_secret" "jwt" {
  name = "image/jwt-secret"
}

data "aws_secretsmanager_secret" "lambda_api_key" {
  name = "image/lambda-api-key"
}