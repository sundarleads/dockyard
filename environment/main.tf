module "workspace" {
  source = "./modules/workspace"

  providers = {
    databricks = databricks.mws
  }

  databricks_account_id      = var.databricks_account_id
  workspace_name             = "${local.prefix}-workspace"
  aws_region                 = var.aws_region
  credentials_id             = databricks_mws_credentials.cross_account.credentials_id
  storage_configuration_id   = databricks_mws_storage_configurations.root.storage_configuration_id
  network_id                 = databricks_mws_networks.this.network_id
  private_access_settings_id = databricks_mws_private_access_settings.this.private_access_settings_id
  metastore_id               = local.metastore_id
  custom_tags                = local.common_tags
}

module "compute" {
  source = "./modules/compute"
  count  = var.enable_compute ? 1 : 0

  providers = {
    databricks = databricks.workspace
  }

  name         = local.prefix
  node_type_id = var.node_type_id
  custom_tags  = local.common_tags

  depends_on = [databricks_mws_permission_assignment.platform_admins]
}
