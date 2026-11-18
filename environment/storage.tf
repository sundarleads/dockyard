# Workspace root bucket.
resource "aws_s3_bucket" "root" {
  #checkov:skip=CKV_AWS_18:Use CloudTrail S3 data events for access audit. A separate log bucket is the choice of the platform owner.
  #checkov:skip=CKV_AWS_144:Cross-region replication is a disaster recovery choice with its own cost. It is not on by default.
  #checkov:skip=CKV2_AWS_62:Databricks does not need bucket event notifications for root storage.
  #checkov:skip=CKV_AWS_145:The workspace root bucket uses SSE-S3. Customer-managed keys for workspace storage are a separate Databricks set-up.
  bucket        = "${local.prefix}-databricks-root-${data.aws_caller_identity.current.account_id}"
  force_destroy = var.force_destroy_buckets
}

resource "aws_s3_bucket_public_access_block" "root" {
  bucket                  = aws_s3_bucket.root.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "root" {
  bucket = aws_s3_bucket.root.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "root" {
  bucket = aws_s3_bucket.root.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "root" {
  bucket = aws_s3_bucket.root.id

  rule {
    id     = "clean-up"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.root]
}

resource "aws_s3_bucket_versioning" "root" {
  bucket = aws_s3_bucket.root.id

  versioning_configuration {
    status = "Enabled"
  }
}

data "databricks_aws_bucket_policy" "root" {
  provider                 = databricks.mws
  bucket                   = aws_s3_bucket.root.bucket
  databricks_e2_account_id = var.databricks_account_id
}

resource "aws_s3_bucket_policy" "root" {
  bucket     = aws_s3_bucket.root.id
  policy     = data.databricks_aws_bucket_policy.root.json
  depends_on = [aws_s3_bucket_public_access_block.root]
}

resource "databricks_mws_storage_configurations" "root" {
  provider                   = databricks.mws
  account_id                 = var.databricks_account_id
  storage_configuration_name = "${local.prefix}-root-storage"
  bucket_name                = aws_s3_bucket.root.bucket
}
