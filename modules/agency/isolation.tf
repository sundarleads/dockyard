# Bind the catalog, the credential and the location to the agency
# workspaces only. Other workspaces on the metastore cannot use them.
locals {
  securables = {
    catalog            = databricks_catalog.this.name
    storage_credential = module.storage.storage_credential_name
    external_location  = module.storage.external_location_name
  }

  bindings = {
    for pair in setproduct(keys(local.securables), var.workspace_ids) :
    "${pair[0]}-${pair[1]}" => { type = pair[0], workspace_id = pair[1] }
  }
}

resource "databricks_workspace_binding" "this" {
  for_each = local.bindings
  provider = databricks.workspace

  securable_type = each.value.type
  securable_name = local.securables[each.value.type]
  workspace_id   = each.value.workspace_id
  binding_type   = "BINDING_TYPE_READ_WRITE"
}
