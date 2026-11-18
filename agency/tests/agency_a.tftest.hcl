# T13: the agency-a example. Run with the example tfvars file:
#   terraform test -var-file=tfvars/agency-a.tfvars
# Mock providers only.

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

run "agency_a_onboarding" {
  assert {
    condition     = output.catalog_name == "agency_a_prd"
    error_message = "Agency A must get the catalog agency_a_prd."
  }

  assert {
    condition     = output.bucket_name == "acme-agency-a-prd-111122223333"
    error_message = "Agency A bucket name is wrong."
  }

  assert {
    condition     = output.landing_volume_path == "/Volumes/agency_a_prd/bronze/landing"
    error_message = "Agency A landing volume path is wrong."
  }

  assert {
    condition     = length(output.abac_policy_names) == 2
    error_message = "Agency A must get 2 ABAC policies."
  }

  assert {
    condition     = output.resource_summary["2 catalog"].schemas == ["bronze", "silver", "gold"]
    error_message = "Agency A must get the bronze, silver and gold schemas."
  }
}
