# Normal (not governed) tags on the catalog: agency, env and cost_centre.
resource "databricks_entity_tag_assignment" "catalog" {
  for_each = local.tags
  provider = databricks.workspace

  entity_type = "catalogs"
  entity_name = databricks_catalog.this.name
  tag_key     = each.key
  tag_value   = each.value
}

# ABAC column mask: analysts see "****" in each column with the governed tag
# personal_data. Agency admins are not affected.
resource "databricks_policy_info" "mask_personal_data" {
  provider = databricks.workspace

  name                  = "${local.catalog_name}_mask_personal_data"
  comment               = "Masks personal data for ${var.agency_name} analysts. Managed by Dockyard."
  on_securable_type     = "CATALOG"
  on_securable_fullname = databricks_catalog.this.name
  policy_type           = "POLICY_TYPE_COLUMN_MASK"
  for_securable_type    = "TABLE"
  to_principals         = [local.group_names["analysts"]]
  except_principals     = [local.group_names["admins"]]

  match_columns = [
    {
      condition = "hasTag('personal_data')"
      alias     = "personal_col"
    }
  ]

  column_mask = {
    function_name = local.function_names["mask_personal_data"]
    on_column     = "personal_col"
  }

  depends_on = [databricks_grants.catalog]
}

# ABAC row filter: analysts see no rows of a table with the governed tag
# sensitivity = restricted.
resource "databricks_policy_info" "filter_restricted" {
  provider = databricks.workspace

  name                  = "${local.catalog_name}_filter_restricted"
  comment               = "Hides restricted tables from ${var.agency_name} analysts. Managed by Dockyard."
  on_securable_type     = "CATALOG"
  on_securable_fullname = databricks_catalog.this.name
  policy_type           = "POLICY_TYPE_ROW_FILTER"
  for_securable_type    = "TABLE"
  to_principals         = [local.group_names["analysts"]]
  except_principals     = [local.group_names["admins"]]
  when_condition        = "hasTagValue('sensitivity', 'restricted')"

  row_filter = {
    function_name = local.function_names["filter_restricted"]
  }

  depends_on = [databricks_grants.catalog]
}
