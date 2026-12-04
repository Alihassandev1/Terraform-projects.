
# Retrieve the actual Secrets Manager secret
data "aws_secretsmanager_secret" "image" {
  name = "image"
}

# Retrieve its current version and JSON value
data "aws_secretsmanager_secret_version" "image" {
  secret_id = data.aws_secretsmanager_secret.image.id
}

# Extract individual credentials
locals {
  image_secrets = jsondecode(
    data.aws_secretsmanager_secret_version.image.secret_string
  )

  jwt_secret = local.image_secrets["image/backend/jwt-secret"]

  lambda_api_key = local.image_secrets["image/lambda/api-key"]
}
