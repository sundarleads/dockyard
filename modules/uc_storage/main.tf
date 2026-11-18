# One S3 bucket for Unity Catalog, with its IAM role, storage credential and
# external location. The platform part and each agency use this module.

locals {
  role_arn = "arn:aws:iam::${var.aws_account_id}:role/${var.role_name}"
  use_kms  = var.kms_key_arn != null
}

resource "aws_s3_bucket" "this" {
  #checkov:skip=CKV_AWS_18:Use CloudTrail S3 data events and Unity Catalog audit logs for access audit.
  #checkov:skip=CKV_AWS_144:Cross-region replication is a disaster recovery choice with its own cost. It is not on by default.
  #checkov:skip=CKV2_AWS_62:Databricks managed file events set up notifications when an agency needs them.
  bucket        = var.bucket_name
  force_destroy = var.force_destroy
  tags          = var.tags
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id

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

  depends_on = [aws_s3_bucket_versioning.this]
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = local.use_kms ? "aws:kms" : "AES256"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = local.use_kms
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# The credential refers to the role ARN as text. The role needs the external
# ID of the credential, so a direct reference makes a circular link.
resource "databricks_storage_credential" "this" {
  name           = var.credential_name
  owner          = var.owner
  isolation_mode = var.isolated ? "ISOLATION_MODE_ISOLATED" : "ISOLATION_MODE_OPEN"
  comment        = "Managed by Dockyard"

  aws_iam_role {
    role_arn = local.role_arn
  }
}

# Trust policy: the Unity Catalog master role and the role itself
# (self-assuming), with the external ID of the credential.
data "databricks_aws_unity_catalog_assume_role_policy" "this" {
  aws_account_id = var.aws_account_id
  role_name      = var.role_name
  external_id    = databricks_storage_credential.this.aws_iam_role[0].external_id
}

data "databricks_aws_unity_catalog_policy" "this" {
  aws_account_id = var.aws_account_id
  bucket_name    = aws_s3_bucket.this.bucket
  role_name      = var.role_name
  kms_name       = var.kms_key_arn
}

resource "aws_iam_role" "this" {
  name               = var.role_name
  assume_role_policy = data.databricks_aws_unity_catalog_assume_role_policy.this.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "this" {
  name   = var.role_name
  role   = aws_iam_role.this.id
  policy = data.databricks_aws_unity_catalog_policy.this.json
}

# IAM changes take time to reach all AWS regions. Wait before Databricks
# checks the external location.
resource "time_sleep" "iam_propagation" {
  depends_on      = [aws_iam_role_policy.this, aws_iam_role.this]
  create_duration = "30s"
}

resource "databricks_external_location" "this" {
  name            = var.location_name
  url             = "s3://${aws_s3_bucket.this.bucket}/"
  credential_name = databricks_storage_credential.this.name
  owner           = var.owner
  isolation_mode  = var.isolated ? "ISOLATION_MODE_ISOLATED" : "ISOLATION_MODE_OPEN"
  comment         = "Managed by Dockyard"

  depends_on = [time_sleep.iam_propagation]
}
