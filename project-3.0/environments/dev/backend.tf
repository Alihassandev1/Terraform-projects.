terraform {
  backend "s3" {
    bucket       = "terraform-state-bucket.io"
    key          = "giant-project/environments/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}