# Unity Catalog metastore. Databricks allows one metastore for each region
# in an account, so all workspaces in the region share it.
#   create_metastore = true:  this platform creates it (first platform only).
#   create_metastore = false: use the metastore that exists in the region.
#
# The metastore has no root storage. Each catalog sets its own storage_root,
# as the provider docs recommend.

resource "databricks_metastore" "this" {
  count    = var.create_metastore ? 1 : 0
  provider = databricks.mws

  name          = "${var.aws_region}-metastore"
  region        = var.aws_region
  owner         = databricks_group.platform_admins.display_name
  force_destroy = false
}

data "databricks_metastore" "existing" {
  count    = var.create_metastore ? 0 : 1
  provider = databricks.mws
  region   = var.aws_region
}

locals {
  metastore_id = var.create_metastore ? databricks_metastore.this[0].id : data.databricks_metastore.existing[0].id
}
