# Dockyard agency module tests (T3 to T11). Mock providers only.

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"vpc-flow-logs.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "aws_availability_zones" {
    defaults = {
      names = [
        "ap-southeast-1a",
        "ap-southeast-1b",
        "ap-southeast-1c",
        "ap-southeast-1d",
        "ap-southeast-1e",
        "ap-southeast-1f",
      ]
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::111122223333:role/mock-role"
    }
  }

  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::mock-bucket"
    }
  }
}

mock_provider "databricks" {
  alias = "mws"

  mock_data "databricks_aws_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_crossaccount_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"ec2:DescribeInstances\",\"Resource\":\"*\"}]}"
    }
  }

  mock_data "databricks_aws_bucket_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::414351767826:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_metastore" {
    defaults = {
      id           = "11111111-2222-3333-4444-555555555555"
      metastore_id = "11111111-2222-3333-4444-555555555555"
    }
  }
  mock_resource "databricks_group" {
    defaults = {
      id = "100000000000001"
    }
  }

  mock_data "databricks_group" {
    defaults = {
      id = "100000000000005"
    }
  }

  mock_resource "databricks_service_principal" {
    defaults = {
      id             = "100000000000002"
      application_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_data "databricks_service_principal" {
    defaults = {
      id = "100000000000004"
    }
  }

  mock_resource "databricks_user" {
    defaults = {
      id = "100000000000003"
    }
  }

  mock_resource "databricks_mws_workspaces" {
    defaults = {
      workspace_id  = 1234567890123456
      workspace_url = "https://dbc-00000000-0000.cloud.databricks.com"
    }
  }
}

mock_provider "databricks" {
  alias = "workspace"

  mock_data "databricks_aws_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_crossaccount_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"ec2:DescribeInstances\",\"Resource\":\"*\"}]}"
    }
  }

  mock_data "databricks_aws_bucket_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::111122223333:root\"},\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_assume_role_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":\"arn:aws:iam::414351767826:root\"},\"Action\":\"sts:AssumeRole\"}]}"
    }
  }

  mock_data "databricks_aws_unity_catalog_policy" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::mock-bucket/*\"}]}"
    }
  }

  mock_data "databricks_metastore" {
    defaults = {
      id           = "11111111-2222-3333-4444-555555555555"
      metastore_id = "11111111-2222-3333-4444-555555555555"
    }
  }
  mock_resource "databricks_group" {
    defaults = {
      id = "100000000000001"
    }
  }

  mock_data "databricks_group" {
    defaults = {
      id = "100000000000005"
    }
  }

  mock_resource "databricks_service_principal" {
    defaults = {
      id             = "100000000000002"
      application_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_data "databricks_service_principal" {
    defaults = {
      id = "100000000000004"
    }
  }

  mock_resource "databricks_user" {
    defaults = {
      id = "100000000000003"
    }
  }

  mock_resource "databricks_mws_workspaces" {
    defaults = {
      workspace_id  = 1234567890123456
      workspace_url = "https://dbc-00000000-0000.cloud.databricks.com"
    }
  }
}

mock_provider "time" {}

variables {
  prefix                = "acme"
  agency_code           = "agency_a"
  agency_name           = "Agency A"
  env                   = "prd"
  cost_centre           = "cc-1001"
  aws_account_id        = "111122223333"
  databricks_account_id = "00000000-0000-0000-0000-000000000000"
  workspace_ids         = [1234567890123456]
  platform_admin_group  = "acme_platform_admins"
  platform_catalog      = "acme_platform"
  tag_steward_group     = "acme_tag_stewards"
  monthly_budget_usd    = 2000
  budget_alert_emails   = ["agency-a-admins@example.com"]
}

run "agency_a_defaults" {
  # T3: naming

  assert {
    condition     = databricks_catalog.this.name == "agency_a_prd"
    error_message = "Catalog name is wrong."
  }

  assert {
    condition     = toset(keys(databricks_schema.this)) == toset(["bronze", "silver", "gold"])
    error_message = "Expected the schemas bronze, silver and gold."
  }

  assert {
    condition     = output.landing_volume_path == "/Volumes/agency_a_prd/bronze/landing"
    error_message = "Landing volume path is wrong."
  }

  assert {
    condition     = output.bucket_name == "acme-agency-a-prd-111122223333"
    error_message = "Bucket name is wrong."
  }

  assert {
    condition     = output.storage_credential_name == "agency_a_prd_cred" && module.storage.external_location_name == "agency_a_prd_root"
    error_message = "Credential or location name is wrong."
  }

  assert {
    condition     = output.group_names == { admins = "agency_a_prd_admins", engineers = "agency_a_prd_engineers", analysts = "agency_a_prd_analysts" }
    error_message = "Group names are wrong."
  }

  assert {
    condition     = databricks_budget_policy.this.policy_name == "agency_a_prd_serverless"
    error_message = "Budget policy name is wrong."
  }

  # Catalog and storage

  assert {
    condition     = databricks_catalog.this.storage_root == "s3://acme-agency-a-prd-111122223333/managed"
    error_message = "Managed tables must go to the agency bucket."
  }

  assert {
    condition     = databricks_volume.landing.volume_type == "EXTERNAL" && databricks_volume.landing.storage_location == "s3://acme-agency-a-prd-111122223333/landing"
    error_message = "The landing volume must be external, in the landing folder of the bucket."
  }

  assert {
    condition     = databricks_catalog.this.owner == "acme_platform_admins" && alltrue([for s in databricks_schema.this : s.owner == "acme_platform_admins"]) && databricks_volume.landing.owner == "acme_platform_admins"
    error_message = "The platform admins group must own the catalog, schemas and volume."
  }

  # T6: identity

  assert {
    condition     = length(databricks_group.this) == 0 && length(data.databricks_group.this) == 3
    error_message = "By default, look up the 3 agency groups and create none."
  }

  assert {
    condition     = length(databricks_mws_permission_assignment.this) == 3
    error_message = "Expected 3 workspace assignments (3 groups, 1 workspace)."
  }

  assert {
    condition     = alltrue([for a in databricks_mws_permission_assignment.this : toset(a.permissions) == toset(["USER"])])
    error_message = "Agency groups must be workspace users only."
  }

  assert {
    condition     = databricks_group_member.admins_are_stewards.member_id == data.databricks_group.this["admins"].id
    error_message = "The agency admins group must join the tag stewards group."
  }

  # T7: grants

  assert {
    condition = { for g in databricks_grants.catalog.grant : g.principal => toset(g.privileges) }["agency_a_prd_engineers"] == toset([
      "USE_CATALOG", "USE_SCHEMA", "CREATE_TABLE", "CREATE_FUNCTION", "SELECT",
      "MODIFY", "REFRESH", "READ_VOLUME", "WRITE_VOLUME",
    ])
    error_message = "Engineer privileges on the catalog are wrong."
  }

  assert {
    condition     = contains({ for g in databricks_grants.catalog.grant : g.principal => g.privileges }["agency_a_prd_admins"], "MANAGE")
    error_message = "Agency admins need MANAGE on the catalog."
  }

  assert {
    condition     = toset({ for g in databricks_grants.catalog.grant : g.principal => g.privileges }["agency_a_prd_analysts"]) == toset(["USE_CATALOG"])
    error_message = "Analysts must get only USE_CATALOG on the catalog."
  }

  assert {
    condition     = databricks_grants.gold.schema == databricks_schema.this["gold"].id
    error_message = "The analyst read grant must be on the gold schema."
  }

  assert {
    condition     = one(databricks_grants.gold.grant).principal == "agency_a_prd_analysts" && toset(one(databricks_grants.gold.grant).privileges) == toset(["USE_SCHEMA", "SELECT"])
    error_message = "Analysts must read gold only."
  }

  # Tags

  assert {
    condition     = { for k, t in databricks_entity_tag_assignment.catalog : k => t.tag_value } == { agency = "agency_a", env = "prd", cost_centre = "cc-1001" }
    error_message = "Catalog tags are wrong."
  }

  # T8: ABAC

  assert {
    condition     = databricks_policy_info.mask_personal_data.column_mask.function_name == "acme_platform.governance.mask_personal_data"
    error_message = "The mask policy must use the platform mask function."
  }

  assert {
    condition     = databricks_policy_info.mask_personal_data.policy_type == "POLICY_TYPE_COLUMN_MASK" && databricks_policy_info.mask_personal_data.match_columns[0].condition == "hasTag('personal_data')"
    error_message = "The mask policy must match columns with the personal_data tag."
  }

  assert {
    condition     = databricks_policy_info.filter_restricted.row_filter.function_name == "acme_platform.governance.filter_restricted" && databricks_policy_info.filter_restricted.when_condition == "hasTagValue('sensitivity', 'restricted')"
    error_message = "The row filter must apply to restricted tables."
  }

  assert {
    condition = alltrue([
      for p in [databricks_policy_info.mask_personal_data, databricks_policy_info.filter_restricted] :
      toset(p.to_principals) == toset(["agency_a_prd_analysts"]) && toset(p.except_principals) == toset(["agency_a_prd_admins"]) && p.on_securable_fullname == "agency_a_prd"
    ])
    error_message = "Both policies are for analysts, except admins, on the agency catalog."
  }

  # T9: cost

  assert {
    condition     = { for t in databricks_budget_policy.this.custom_tags : t.key => t.value } == { agency = "agency_a", env = "prd", cost_centre = "cc-1001" }
    error_message = "Budget policy tags are wrong."
  }

  assert {
    condition     = toset(databricks_budget_policy.this.binding_workspace_ids) == toset([1234567890123456])
    error_message = "The budget policy must be bound to the agency workspace."
  }

  assert {
    condition     = databricks_access_control_rule_set.budget_policy.name == "accounts/00000000-0000-0000-0000-000000000000/budgetPolicies/${databricks_budget_policy.this.policy_id}/ruleSets/default"
    error_message = "Budget policy rule set name is wrong."
  }

  assert {
    condition     = length(databricks_budget.this) == 1 && databricks_budget.this[0].alert_configurations[0].quantity_threshold == "2000"
    error_message = "Expected a monthly budget alert of 2000 USD."
  }

  # T10: isolation

  assert {
    condition     = databricks_catalog.this.isolation_mode == "ISOLATED"
    error_message = "The agency catalog must be isolated."
  }

  assert {
    condition     = length(databricks_workspace_binding.this) == 3 && toset([for b in databricks_workspace_binding.this : b.securable_type]) == toset(["catalog", "storage_credential", "external_location"])
    error_message = "Expected one binding for the catalog, the credential and the location."
  }

  assert {
    condition     = output.resource_summary["7 workspace_binds"] == 3
    error_message = "The resource summary is wrong."
  }
}

run "two_workspaces_and_new_groups" {
  variables {
    create_groups = true
    workspace_ids = [1234567890123456, 6543210987654321]
  }

  assert {
    condition     = length(databricks_group.this) == 3 && length(data.databricks_group.this) == 0
    error_message = "Expected 3 new groups and no lookups."
  }

  assert {
    condition     = length(databricks_mws_permission_assignment.this) == 6
    error_message = "Expected 6 assignments (3 groups, 2 workspaces)."
  }

  assert {
    condition     = length(databricks_workspace_binding.this) == 6
    error_message = "Expected 6 bindings (3 objects, 2 workspaces)."
  }

  assert {
    condition     = toset(databricks_budget_policy.this.binding_workspace_ids) == toset([1234567890123456, 6543210987654321])
    error_message = "The budget policy must be bound to both workspaces."
  }
}

run "no_budget_alert" {
  variables {
    monthly_budget_usd  = null
    budget_alert_emails = []
  }

  assert {
    condition     = length(databricks_budget.this) == 0
    error_message = "No budget alert when monthly_budget_usd is null."
  }
}

# T11: input checks

run "rejects_uppercase_agency_code" {
  command = plan
  variables {
    agency_code = "Agency-A"
  }
  expect_failures = [var.agency_code]
}

run "rejects_double_underscore" {
  command = plan
  variables {
    agency_code = "agency__a"
  }
  expect_failures = [var.agency_code]
}

run "rejects_long_agency_code" {
  command = plan
  variables {
    agency_code = "agency_with_a_very_long_code"
  }
  expect_failures = [var.agency_code]
}

run "rejects_bad_prefix" {
  command = plan
  variables {
    prefix = "Acme-Co"
  }
  expect_failures = [var.prefix]
}

run "rejects_unknown_env" {
  command = plan
  variables {
    env = "prod"
  }
  expect_failures = [var.env]
}

run "rejects_bad_aws_account_id" {
  command = plan
  variables {
    aws_account_id = "1234"
  }
  expect_failures = [var.aws_account_id]
}

run "rejects_no_workspace" {
  command = plan
  variables {
    workspace_ids = []
  }
  expect_failures = [var.workspace_ids]
}

run "rejects_budget_without_emails" {
  command = plan
  variables {
    budget_alert_emails = []
  }
  expect_failures = [var.budget_alert_emails]
}

run "rejects_bad_kms_arn" {
  command = plan
  variables {
    kms_key_arn = "my-key"
  }
  expect_failures = [var.kms_key_arn]
}

run "rejects_negative_budget" {
  command = plan
  variables {
    monthly_budget_usd = -5
  }
  expect_failures = [var.monthly_budget_usd]
}
