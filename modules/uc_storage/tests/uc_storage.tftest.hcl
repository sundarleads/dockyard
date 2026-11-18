# Tests of the shared Unity Catalog storage module. Mock providers only.

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"vpc-flow-logs.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "aws_availability_zones" {
    defaults = {
      names = [
        "ap-southeast-1a",
        "ap-southeast-1b",
        "ap-southeast-1c",
        "ap-southeast-1d",
        "ap-southeast-1e",
        "ap-southeast-1f",
      ]
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::111122223333:role/mock-role"
    }
  }

  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::mock-bucket"
    }
  }
}

mock_provider "databricks" {
  mock_data "databricks_aws_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_crossaccount_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"ec2:DescribeInstances\",\"Resource\":\"*\"}]}"
    }
  }

  mock_data "databricks_aws_bucket_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::414351767826:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_metastore" {
    defaults = {
      id           = "11111111-2222-3333-4444-555555555555"
      metastore_id = "11111111-2222-3333-4444-555555555555"
    }
  }
  mock_resource "databricks_group" {
    defaults = {
      id = "100000000000001"
    }
  }

  mock_data "databricks_group" {
    defaults = {
      id = "100000000000005"
    }
  }

  mock_resource "databricks_service_principal" {
    defaults = {
      id             = "100000000000002"
      application_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_data "databricks_service_principal" {
    defaults = {
      id = "100000000000004"
    }
  }

  mock_resource "databricks_user" {
    defaults = {
      id = "100000000000003"
    }
  }

  mock_resource "databricks_mws_workspaces" {
    defaults = {
      workspace_id  = 1234567890123456
      workspace_url = "https://dbc-00000000-0000.cloud.databricks.com"
    }
  }
}

mock_provider "time" {}

variables {
  aws_account_id  = "111122223333"
  bucket_name     = "acme-agency-a-prd-111122223333"
  role_name       = "acme-agency-a-prd-uc"
  credential_name = "agency_a_prd_cred"
  location_name   = "agency_a_prd_root"
  owner           = "acme_platform_admins"
}

run "defaults_sse_s3_and_isolated" {
  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Bucket versioning must be enabled."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default).sse_algorithm == "AES256"
    error_message = "Without a KMS key, the bucket must use AES256."
  }

  assert {
    condition = (
      aws_s3_bucket_public_access_block.this.block_public_acls &&
      aws_s3_bucket_public_access_block.this.block_public_policy &&
      aws_s3_bucket_public_access_block.this.ignore_public_acls &&
      aws_s3_bucket_public_access_block.this.restrict_public_buckets
    )
    error_message = "All four public access settings must be true."
  }

  assert {
    condition     = aws_s3_bucket_ownership_controls.this.rule[0].object_ownership == "BucketOwnerEnforced"
    error_message = "Object ownership must be BucketOwnerEnforced."
  }

  assert {
    condition     = one(aws_s3_bucket_lifecycle_configuration.this.rule).abort_incomplete_multipart_upload[0].days_after_initiation == 7
    error_message = "Incomplete uploads must be removed after 7 days."
  }

  assert {
    condition     = one(aws_s3_bucket_lifecycle_configuration.this.rule).noncurrent_version_expiration[0].noncurrent_days == 30
    error_message = "Old object versions must expire after 30 days by default."
  }

  assert {
    condition     = aws_s3_bucket.this.force_destroy == false
    error_message = "The bucket must not be force destroyed by default."
  }

  assert {
    condition     = databricks_storage_credential.this.aws_iam_role[0].role_arn == "arn:aws:iam::111122223333:role/acme-agency-a-prd-uc"
    error_message = "The credential must point to the role of this module."
  }

  assert {
    condition     = aws_iam_role.this.name == "acme-agency-a-prd-uc"
    error_message = "The IAM role name is wrong."
  }

  assert {
    condition     = data.databricks_aws_unity_catalog_assume_role_policy.this.external_id == databricks_storage_credential.this.aws_iam_role[0].external_id
    error_message = "The trust policy must use the external ID of the credential."
  }

  assert {
    condition     = data.databricks_aws_unity_catalog_assume_role_policy.this.role_name == aws_iam_role.this.name
    error_message = "The trust policy must allow the role to assume itself."
  }

  assert {
    condition     = data.databricks_aws_unity_catalog_policy.this.kms_name == null
    error_message = "No KMS key in the policy when the bucket uses AES256."
  }

  assert {
    condition     = databricks_storage_credential.this.isolation_mode == "ISOLATION_MODE_ISOLATED" && databricks_external_location.this.isolation_mode == "ISOLATION_MODE_ISOLATED"
    error_message = "Credential and location must be isolated by default."
  }

  assert {
    condition     = databricks_external_location.this.url == "s3://acme-agency-a-prd-111122223333/"
    error_message = "The external location must cover the whole bucket."
  }

  assert {
    condition     = databricks_external_location.this.credential_name == "agency_a_prd_cred"
    error_message = "The external location must use the credential of this module."
  }

  assert {
    condition     = databricks_storage_credential.this.owner == "acme_platform_admins" && databricks_external_location.this.owner == "acme_platform_admins"
    error_message = "The platform admins group must own the credential and the location."
  }

  assert {
    condition     = time_sleep.iam_propagation.create_duration == "30s"
    error_message = "Wait 30 seconds for IAM before the external location."
  }
}

run "kms_key" {
  variables {
    kms_key_arn = "arn:aws:kms:ap-southeast-1:111122223333:key/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default).sse_algorithm == "aws:kms"
    error_message = "With a KMS key, the bucket must use aws:kms."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default).kms_master_key_id == var.kms_key_arn
    error_message = "The bucket must use the given KMS key."
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.this.rule).bucket_key_enabled == true
    error_message = "S3 bucket keys must be on with KMS, to lower the KMS cost."
  }

  assert {
    condition     = data.databricks_aws_unity_catalog_policy.this.kms_name == var.kms_key_arn
    error_message = "The role policy must allow the KMS key."
  }
}

run "open_storage" {
  variables {
    isolated = false
  }

  assert {
    condition     = databricks_storage_credential.this.isolation_mode == "ISOLATION_MODE_OPEN" && databricks_external_location.this.isolation_mode == "ISOLATION_MODE_OPEN"
    error_message = "Credential and location must be open when isolated is false."
  }
}
