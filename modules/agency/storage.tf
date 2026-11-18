module "storage" {
  source = "../uc_storage"

  providers = {
    aws        = aws
    databricks = databricks.workspace
    time       = time
  }

  aws_account_id  = var.aws_account_id
  bucket_name     = local.bucket_name
  role_name       = local.role_name
  credential_name = "${local.catalog_name}_cred"
  location_name   = "${local.catalog_name}_root"
  owner           = var.platform_admin_group
  isolated        = true
  kms_key_arn     = var.kms_key_arn
  force_destroy   = var.force_destroy_bucket
  tags            = merge(local.tags, { Agency = var.agency_name })
}
