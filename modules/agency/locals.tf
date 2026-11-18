locals {
  # Naming rules (design spec, section 6).
  catalog_name = "${var.agency_code}_${var.env}"
  aws_name     = replace(local.catalog_name, "_", "-")
  bucket_name  = "${var.prefix}-${local.aws_name}-${var.aws_account_id}"
  role_name    = "${var.prefix}-${local.aws_name}-uc"

  group_names = {
    admins    = "${local.catalog_name}_admins"
    engineers = "${local.catalog_name}_engineers"
    analysts  = "${local.catalog_name}_analysts"
  }

  schemas = ["bronze", "silver", "gold"]

  # Normal tags on the catalog and cost tags on serverless usage.
  tags = {
    agency      = var.agency_code
    env         = var.env
    cost_centre = var.cost_centre
  }

  function_names = {
    mask_personal_data = "${var.platform_catalog}.governance.mask_personal_data"
    filter_restricted  = "${var.platform_catalog}.governance.filter_restricted"
  }
}
