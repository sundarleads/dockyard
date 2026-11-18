# Agency groups. Most platforms sync groups from the identity provider, so
# the default is to look them up. Set create_groups = true to create them.
resource "databricks_group" "this" {
  for_each = var.create_groups ? local.group_names : {}
  provider = databricks.mws

  display_name = each.value
}

data "databricks_group" "this" {
  for_each = var.create_groups ? {} : local.group_names
  provider = databricks.mws

  display_name = each.value
}

locals {
  group_ids  = var.create_groups ? { for k, g in databricks_group.this : k => g.id } : { for k, g in data.databricks_group.this : k => g.id }
  group_acls = var.create_groups ? { for k, g in databricks_group.this : k => g.acl_principal_id } : { for k, g in data.databricks_group.this : k => g.acl_principal_id }

  # One assignment for each group and workspace.
  assignments = {
    for pair in setproduct(keys(local.group_names), var.workspace_ids) :
    "${pair[0]}-${pair[1]}" => { group = pair[0], workspace_id = pair[1] }
  }
}

resource "databricks_mws_permission_assignment" "this" {
  for_each = local.assignments
  provider = databricks.mws

  workspace_id = each.value.workspace_id
  principal_id = local.group_ids[each.value.group]
  permissions  = ["USER"]
}

# Agency admins can assign the governed tags.
data "databricks_group" "tag_stewards" {
  provider     = databricks.mws
  display_name = var.tag_steward_group
}

resource "databricks_group_member" "admins_are_stewards" {
  provider  = databricks.mws
  group_id  = data.databricks_group.tag_stewards.id
  member_id = local.group_ids["admins"]
}
