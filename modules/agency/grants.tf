# Grants (design spec, section 8). databricks_grants is authoritative: it
# removes grants that people add in the UI. Change grants here only.

locals {
  catalog_privileges = {
    admins = [
      "USE_CATALOG", "USE_SCHEMA", "CREATE_SCHEMA", "CREATE_TABLE", "CREATE_FUNCTION",
      "CREATE_VOLUME", "SELECT", "MODIFY", "READ_VOLUME", "WRITE_VOLUME", "APPLY_TAG", "MANAGE",
    ]
    engineers = [
      "USE_CATALOG", "USE_SCHEMA", "CREATE_TABLE", "CREATE_FUNCTION", "SELECT",
      "MODIFY", "REFRESH", "READ_VOLUME", "WRITE_VOLUME",
    ]
    analysts = ["USE_CATALOG"]
  }
}

resource "databricks_grants" "catalog" {
  provider = databricks.workspace
  catalog  = databricks_catalog.this.name

  dynamic "grant" {
    for_each = local.catalog_privileges
    content {
      principal  = local.group_names[grant.key]
      privileges = grant.value
    }
  }

  depends_on = [databricks_mws_permission_assignment.this]
}

# Analysts read the gold layer only.
resource "databricks_grants" "gold" {
  provider = databricks.workspace
  schema   = databricks_schema.this["gold"].id

  grant {
    principal  = local.group_names["analysts"]
    privileges = ["USE_SCHEMA", "SELECT"]
  }

  depends_on = [databricks_mws_permission_assignment.this]
}
