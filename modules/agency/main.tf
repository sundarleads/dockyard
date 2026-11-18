# Catalog, schemas and landing volume of the agency.

resource "databricks_catalog" "this" {
  provider       = databricks.workspace
  name           = local.catalog_name
  storage_root   = "${module.storage.bucket_url}managed"
  owner          = var.platform_admin_group
  isolation_mode = "ISOLATED"
  comment        = "${var.agency_name} (${var.env}). Managed by Dockyard."

  depends_on = [module.storage]
}

resource "databricks_schema" "this" {
  for_each = toset(local.schemas)
  provider = databricks.workspace

  catalog_name = databricks_catalog.this.name
  name         = each.key
  owner        = var.platform_admin_group
  comment      = "${title(each.key)} layer of ${var.agency_name}."
}

# Landing volume for files that come from outside Databricks.
resource "databricks_volume" "landing" {
  provider         = databricks.workspace
  catalog_name     = databricks_catalog.this.name
  schema_name      = databricks_schema.this["bronze"].name
  name             = "landing"
  volume_type      = "EXTERNAL"
  storage_location = "${module.storage.bucket_url}landing"
  owner            = var.platform_admin_group
  comment          = "Landing area for ${var.agency_name} files."
}
