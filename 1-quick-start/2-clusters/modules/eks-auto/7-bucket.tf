locals {
  name = "devopsday-logs"
}

resource "aws_s3_bucket" "logs_central" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = "${local.name}-central"
}

resource "aws_s3_bucket" "logs_glacier" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = "${local.name}-glacier"
}

resource "aws_s3_bucket_ownership_controls" "logs_central" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = aws_s3_bucket.logs_central[0].id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_ownership_controls" "logs_glacier" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = aws_s3_bucket.logs_glacier[0].id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "logs_central" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = aws_s3_bucket.logs_central[0].id
  acl    = "private"

  depends_on = [
    aws_s3_bucket_ownership_controls.logs_central
  ]
}

resource "aws_s3_bucket_acl" "logs_glacier" {
  count = var.create_logs_bucket ? 1 : 0

  bucket = aws_s3_bucket.logs_glacier[0].id
  acl    = "private"

  depends_on = [
    aws_s3_bucket_ownership_controls.logs_glacier
  ]
}

resource "aws_iam_policy" "logs_central" {
  count = var.create_logs_bucket ? 1 : 0

  name        = "${local.name}-central-policy"
  description = "Policy for ${local.name}-central bucket"
  policy = jsonencode({
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:*",
        ]
        Resource = [
          aws_s3_bucket.logs_central[0].arn,
          "${aws_s3_bucket.logs_central[0].arn}/*"
        ]
      },
    ]
    Version = "2012-10-17"
  })
}

resource "aws_iam_policy" "logs_glacier" {
  count = var.create_logs_bucket ? 1 : 0

  name        = "${local.name}-glacier-policy"
  description = "Policy for ${local.name}-glacier bucket"
  policy = jsonencode({
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:*",
        ]
        Resource = [
          aws_s3_bucket.logs_glacier[0].arn,
          "${aws_s3_bucket.logs_glacier[0].arn}/*"
        ]
      },
    ]
    Version = "2012-10-17"
  })
}
