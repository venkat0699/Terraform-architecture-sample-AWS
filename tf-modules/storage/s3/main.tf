# Create an S3 bucket
resource "aws_s3_bucket" "bucket" {
  bucket = var.bucket_name
  acl    = "private"
  tags = merge(
    var.common_tags
  )
}

# Upload scripts to the S3 bucket
resource "aws_s3_object" "glue_scripts" {
  for_each = var.scripts

  bucket = aws_s3_bucket.bucket.id
  key    = each.key
  source = each.value
}
