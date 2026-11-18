# Onboard one agency. One tfvars file for each agency:
#   terraform apply -var-file=tfvars/agency-a.tfvars

locals {
  platform_admin_group = coalesce(var.platform_admin_group, "${var.prefix}_platform_admins")
  platform_catalog     = coalesce(var.platform_catalog, "${var.prefix}_platform")
  tag_steward_group    = coalesce(var.tag_steward_group, "${var.prefix}_tag_stewards")
}

module "agency" {
  source = "../modules/agency"

  providers = {
    aws                  = aws
    databricks.mws       = databricks.mws
    databricks.workspace = databricks.workspace
    time                 = time
  }

  prefix                = var.prefix
  agency_code           = var.agency_code
  agency_name           = var.agency_name
  env                   = var.env
  cost_centre           = var.cost_centre
  aws_account_id        = var.aws_account_id
  kms_key_arn           = var.kms_key_arn
  databricks_account_id = var.databricks_account_id
  workspace_ids         = var.workspace_ids
  platform_admin_group  = local.platform_admin_group
  platform_catalog      = local.platform_catalog
  tag_steward_group     = local.tag_steward_group
  create_groups         = var.create_groups
  monthly_budget_usd    = var.monthly_budget_usd
  budget_alert_emails   = var.budget_alert_emails
  force_destroy_bucket  = var.force_destroy_bucket
}
