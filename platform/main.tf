data "aws_caller_identity" "current" {}

data "databricks_group" "platform_admins" {
  provider     = databricks.mws
  display_name = local.platform_admin_group
}

locals {
  platform_admin_group = coalesce(var.platform_admin_group, "${var.prefix}_platform_admins")
  tag_steward_group    = coalesce(var.tag_steward_group, "${var.prefix}_tag_stewards")
  platform_catalog     = coalesce(var.platform_catalog, "${var.prefix}_platform")

  aws_account_id = data.aws_caller_identity.current.account_id
  bucket_name    = "${var.prefix}-platform-${var.aws_region}-${local.aws_account_id}"
  role_name      = "${var.prefix}-platform-${var.aws_region}-uc"
  function_names = {
    mask_personal_data = "${local.platform_catalog}.governance.mask_personal_data"
    filter_restricted  = "${local.platform_catalog}.governance.filter_restricted"
  }
}

# The platform admins group can create catalogs, credentials and locations.
# databricks_grant changes only the grants of this one group, so other
# grants on the shared metastore stay as they are.
resource "databricks_grant" "metastore" {
  provider   = databricks.workspace
  metastore  = var.metastore_id
  principal  = local.platform_admin_group
  privileges = ["CREATE_CATALOG", "CREATE_EXTERNAL_LOCATION", "CREATE_STORAGE_CREDENTIAL"]
}

# Storage for the platform catalog. It is open to all workspaces, because
# the ABAC policies of each agency call the functions in it.
module "storage" {
  source = "../modules/uc_storage"

  providers = {
    aws        = aws
    databricks = databricks.workspace
    time       = time
  }

  aws_account_id  = local.aws_account_id
  bucket_name     = local.bucket_name
  role_name       = local.role_name
  credential_name = "${local.platform_catalog}_cred"
  location_name   = "${local.platform_catalog}_root"
  owner           = local.platform_admin_group
  isolated        = false
  force_destroy   = var.force_destroy_buckets

  depends_on = [databricks_grant.metastore]
}

resource "databricks_catalog" "platform" {
  provider       = databricks.workspace
  name           = local.platform_catalog
  storage_root   = "${module.storage.bucket_url}managed"
  owner          = local.platform_admin_group
  isolation_mode = "OPEN"
  comment        = "Dockyard shared governance objects. Managed by Terraform."

  depends_on = [module.storage]
}

resource "databricks_schema" "governance" {
  provider     = databricks.workspace
  catalog_name = databricks_catalog.platform.name
  name         = "governance"
  owner        = local.platform_admin_group
  comment      = "ABAC mask and filter functions. Created by scripts/create-abac-functions.sh."
}

resource "databricks_grants" "platform_catalog" {
  provider = databricks.workspace
  catalog  = databricks_catalog.platform.name

  grant {
    principal  = "account users"
    privileges = ["USE_CATALOG"]
  }
}

resource "databricks_grants" "governance_schema" {
  provider = databricks.workspace
  schema   = databricks_schema.governance.id

  grant {
    principal  = "account users"
    privileges = ["USE_SCHEMA", "EXECUTE"]
  }
}

# Tag stewards: the people who can assign governed tags. The platform admins
# group is a member. Each agency adds its own admins group.
resource "databricks_group" "tag_stewards" {
  provider     = databricks.mws
  display_name = local.tag_steward_group
}

resource "databricks_group_member" "platform_admins_are_stewards" {
  provider  = databricks.mws
  group_id  = databricks_group.tag_stewards.id
  member_id = data.databricks_group.platform_admins.id
}

resource "databricks_tag_policy" "this" {
  for_each = var.create_governed_tags ? var.governed_tags : {}
  provider = databricks.workspace

  tag_key     = each.key
  description = each.value.description
  values      = [for v in each.value.values : { name = v }]
}

# One rule set for each governed tag. It is authoritative: it holds all
# rules for the tag.
resource "databricks_access_control_rule_set" "tag_policy" {
  for_each = databricks_tag_policy.this
  provider = databricks.mws

  name = "accounts/${var.databricks_account_id}/tagPolicies/${each.value.id}/ruleSets/default"

  grant_rules {
    principals = [data.databricks_group.platform_admins.acl_principal_id]
    role       = "roles/tagPolicy.manager"
  }

  grant_rules {
    principals = [databricks_group.tag_stewards.acl_principal_id]
    role       = "roles/tagPolicy.assigner"
  }
}

# Small serverless SQL warehouse. The ABAC function script uses it, and
# platform admins can use it for checks.
resource "databricks_sql_endpoint" "platform" {
  provider                  = databricks.workspace
  name                      = "${var.prefix}-platform-sql"
  cluster_size              = "2X-Small"
  max_num_clusters          = 1
  auto_stop_mins            = 10
  enable_serverless_compute = true
  warehouse_type            = "PRO"
}

resource "databricks_permissions" "platform_sql" {
  provider        = databricks.workspace
  sql_endpoint_id = databricks_sql_endpoint.platform.id

  access_control {
    group_name       = local.platform_admin_group
    permission_level = "CAN_MANAGE"
  }
}
