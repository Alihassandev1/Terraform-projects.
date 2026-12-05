import {
    to = aws_s3_bucket.imported_bucket
    id = "amzn-first-s3-bucket.io"
}

resource "aws_s3_bucket" "imported_bucket" {
  bucket = "amzn-first-s3-bucket.io"
  tags = {
    Name = "imported_bucket"
    Environment = "dev"
    Import = "true"
  }
}

resource "aws_s3_bucket_cors_configuration" "image_bucket" {
  bucket = aws_s3_bucket.imported_bucket.bucket

  cors_rule {
    allowed_origins = [var.alb_origin]
    allowed_methods = ["PUT", "GET", "HEAD"]
    allowed_headers = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}