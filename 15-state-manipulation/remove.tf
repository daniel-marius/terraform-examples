removed {
  from = aws_s3_bucket.mu_bucket

  lifecycle {
    destroy = true
  }
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "random-bucket-001"
}