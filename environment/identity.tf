# Platform admins group. It is the workspace admin and the owner of all
# Unity Catalog objects, so that no object depends on one person.
resource "databricks_group" "platform_admins" {
  provider     = databricks.mws
  display_name = local.platform_admin_group
}

# First platform admin. force = true adopts the user when the user exists in
# the account already.
resource "databricks_user" "admin" {
  provider     = databricks.mws
  user_name    = var.admin_user_email
  display_name = var.admin_display_name
  force        = true

  lifecycle {
    ignore_changes = [display_name]
  }
}

resource "databricks_group_member" "admin_user" {
  provider  = databricks.mws
  group_id  = databricks_group.platform_admins.id
  member_id = databricks_user.admin.id
}

# The service principal that runs Terraform. It must be a member, because it
# manages objects that the group owns.
data "databricks_service_principal" "deployer" {
  provider       = databricks.mws
  application_id = var.deployer_application_id
}

resource "databricks_group_member" "deployer" {
  provider  = databricks.mws
  group_id  = databricks_group.platform_admins.id
  member_id = data.databricks_service_principal.deployer.id
}

# Service principal for jobs and CI inside the workspace.
resource "databricks_service_principal" "app" {
  provider     = databricks.mws
  display_name = "${local.prefix}-sp"
}

resource "databricks_mws_permission_assignment" "platform_admins" {
  provider     = databricks.mws
  workspace_id = module.workspace.workspace_id
  principal_id = databricks_group.platform_admins.id
  permissions  = ["ADMIN"]
}

resource "databricks_mws_permission_assignment" "app_sp" {
  provider     = databricks.mws
  workspace_id = module.workspace.workspace_id
  principal_id = databricks_service_principal.app.id
  permissions  = ["USER"]
}
