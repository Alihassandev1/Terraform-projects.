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