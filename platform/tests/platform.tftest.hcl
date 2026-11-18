# Dockyard platform tests (T12). Mock providers only.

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

  mock_resource "databricks_sql_endpoint" {
    defaults = {
      id = "0123456789abcdef"
    }
  }
}

mock_provider "time" {}

variables {
  prefix                = "acme"
  aws_region            = "ap-southeast-1"
  databricks_account_id = "00000000-0000-0000-0000-000000000000"
  workspace_url         = "https://dbc-00000000-0000.cloud.databricks.com"
  metastore_id          = "11111111-2222-3333-4444-555555555555"
}

run "platform_defaults" {
  assert {
    condition     = module.storage.bucket_name == "acme-platform-ap-southeast-1-111122223333"
    error_message = "Platform bucket name is wrong."
  }

  assert {
    condition     = databricks_catalog.platform.name == "acme_platform" && databricks_catalog.platform.isolation_mode == "OPEN"
    error_message = "The platform catalog must be open to all workspaces."
  }

  assert {
    condition     = databricks_catalog.platform.storage_root == "s3://acme-platform-ap-southeast-1-111122223333/managed"
    error_message = "The platform catalog must store managed data in the platform bucket."
  }

  assert {
    condition     = databricks_catalog.platform.owner == "acme_platform_admins" && databricks_schema.governance.owner == "acme_platform_admins"
    error_message = "The platform admins group must own the catalog and the schema."
  }

  assert {
    condition     = toset(databricks_grant.metastore.privileges) == toset(["CREATE_CATALOG", "CREATE_EXTERNAL_LOCATION", "CREATE_STORAGE_CREDENTIAL"])
    error_message = "Metastore privileges of the platform admins are wrong."
  }

  assert {
    condition     = databricks_grant.metastore.principal == "acme_platform_admins"
    error_message = "Only the platform admins group gets metastore privileges."
  }

  assert {
    condition     = length(databricks_tag_policy.this) == 2
    error_message = "Expected 2 governed tags."
  }

  assert {
    condition     = toset([for v in databricks_tag_policy.this["sensitivity"].values : v.name]) == toset(["public", "internal", "restricted"])
    error_message = "The sensitivity values are wrong."
  }

  assert {
    condition     = toset([for v in databricks_tag_policy.this["personal_data"].values : v.name]) == toset(["nric", "name", "contact", "address", "other"])
    error_message = "The personal_data values are wrong."
  }

  assert {
    condition     = length(databricks_access_control_rule_set.tag_policy) == 2
    error_message = "Expected one rule set for each governed tag."
  }

  assert {
    condition     = startswith(databricks_access_control_rule_set.tag_policy["sensitivity"].name, "accounts/00000000-0000-0000-0000-000000000000/tagPolicies/")
    error_message = "The rule set name must point to the tag policy in this account."
  }

  assert {
    condition     = contains([for r in databricks_access_control_rule_set.tag_policy["personal_data"].grant_rules : r.role], "roles/tagPolicy.assigner")
    error_message = "The tag stewards must be able to assign personal_data."
  }

  assert {
    condition     = databricks_group.tag_stewards.display_name == "acme_tag_stewards"
    error_message = "Tag steward group name is wrong."
  }

  assert {
    condition     = [for g in databricks_grants.platform_catalog.grant : g.principal] == ["account users"]
    error_message = "Only account users get grants on the platform catalog."
  }

  assert {
    condition     = toset(one(databricks_grants.governance_schema.grant).privileges) == toset(["USE_SCHEMA", "EXECUTE"])
    error_message = "Account users need USE_SCHEMA and EXECUTE on the governance schema."
  }

  assert {
    condition     = databricks_sql_endpoint.platform.enable_serverless_compute == true && databricks_sql_endpoint.platform.auto_stop_mins == 10
    error_message = "The platform warehouse must be serverless and stop after 10 minutes."
  }

  assert {
    condition     = output.abac_function_names.mask_personal_data == "acme_platform.governance.mask_personal_data"
    error_message = "ABAC function names are wrong."
  }

  assert {
    condition     = output.sql_warehouse_id == "0123456789abcdef"
    error_message = "The warehouse ID output is wrong."
  }
}

run "second_platform_uses_existing_tags" {
  variables {
    create_governed_tags = false
  }

  assert {
    condition     = length(databricks_tag_policy.this) == 0 && length(databricks_access_control_rule_set.tag_policy) == 0
    error_message = "No governed tags or rule sets when create_governed_tags is false."
  }
}

run "rejects_missing_personal_data_tag" {
  command = plan

  variables {
    governed_tags = {
      sensitivity = {
        description = "Sensitivity."
        values      = ["public", "restricted"]
      }
    }
  }

  expect_failures = [var.governed_tags]
}

run "rejects_bad_prefix" {
  command = plan
  variables {
    prefix = "Acme-Co"
  }
  expect_failures = [var.prefix]
}

run "rejects_bad_catalog_name" {
  command = plan

  variables {
    platform_catalog = "Dy-Platform"
  }

  expect_failures = [var.platform_catalog]
}
