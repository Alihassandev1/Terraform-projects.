data "aws_secretsmanager_secret" "image" {
  name = "image"
}

data "aws_secretsmanager_secret_version" "image" {
  secret_id = data.aws_secretsmanager_secret.image.id
}

locals {
  image_secrets = jsondecode(
    data.aws_secretsmanager_secret_version.image.secret_string
  )

  lambda_api_key = local.image_secrets["image/lambda/api-key"]
}
