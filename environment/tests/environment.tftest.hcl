# Dockyard environment tests. Mock providers only: no AWS or Databricks
# account is necessary.

mock_provider "aws" {
  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:ap-southeast-1:111122223333:log-group:mock"
    }
  }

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

  mock_resource "databricks_group" {
    defaults = {
      id = "100000000000001"
    }
  }

  mock_resource "databricks_service_principal" {
    defaults = {
      id             = "100000000000002"
      application_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_resource "databricks_user" {
    defaults = {
      id = "100000000000003"
    }
  }

  mock_data "databricks_service_principal" {
    defaults = {
      id = "100000000000004"
    }
  }

  mock_resource "databricks_mws_workspaces" {
    defaults = {
      workspace_id  = 1234567890123456
      workspace_url = "https://dbc-00000000-0000.cloud.databricks.com"
    }
  }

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
}

mock_provider "time" {}

# The VPC module has its own tests (vpc.tftest.hcl). Here it gives fixed
# outputs, so that each subnet has its own ID.
override_module {
  target = module.vpc
  outputs = {
    vpc_id                 = "vpc-0000000000000000a"
    private_subnet_ids     = ["subnet-00000000000000001", "subnet-00000000000000002"]
    endpoint_subnet_ids    = ["subnet-00000000000000011", "subnet-00000000000000012"]
    private_route_table_id = "rtb-0000000000000000a"
    workspace_sg_id        = "sg-0000000000000000a"
    endpoint_sg_id         = "sg-0000000000000000b"
    nat_public_ip          = "203.0.113.10"
  }
}

variables {
  prefix                  = "acme"
  env                     = "prd"
  app_id                  = "0001"
  aws_region              = "ap-southeast-1"
  databricks_account_id   = "00000000-0000-0000-0000-000000000000"
  deployer_application_id = "11111111-1111-1111-1111-111111111111"
  admin_user_email        = "platform-admin@example.com"
  admin_display_name      = "Platform Admin"
}

# T2: environment root

run "environment_defaults" {
  command = plan

  assert {
    condition     = length(databricks_metastore.this) == 0 && length(data.databricks_metastore.existing) == 1
    error_message = "By default, the environment uses the metastore that exists in the region."
  }

  assert {
    condition     = length(module.compute) == 0
    error_message = "No cluster by default."
  }

  assert {
    condition     = databricks_group.platform_admins.display_name == "acme_platform_admins"
    error_message = "Platform admins group name is wrong."
  }

  assert {
    condition     = toset(databricks_mws_permission_assignment.platform_admins.permissions) == toset(["ADMIN"])
    error_message = "The platform admins group must be workspace admin."
  }

  assert {
    condition     = toset(databricks_mws_permission_assignment.app_sp.permissions) == toset(["USER"])
    error_message = "The app service principal must be a workspace user only."
  }

  assert {
    condition     = aws_s3_bucket.root.bucket == "acme-prd-databricks-root-111122223333"
    error_message = "Root bucket name is wrong."
  }

  assert {
    condition     = aws_s3_bucket.root.force_destroy == false
    error_message = "The root bucket must not be force destroyed by default."
  }

  assert {
    condition     = aws_s3_bucket_versioning.root.versioning_configuration[0].status == "Enabled"
    error_message = "Root bucket versioning must be enabled."
  }

  assert {
    condition = (
      aws_s3_bucket_public_access_block.root.block_public_acls &&
      aws_s3_bucket_public_access_block.root.block_public_policy &&
      aws_s3_bucket_public_access_block.root.ignore_public_acls &&
      aws_s3_bucket_public_access_block.root.restrict_public_buckets
    )
    error_message = "All four public access settings must be true."
  }

  assert {
    condition     = length(aws_vpc_endpoint.interface) == 4
    error_message = "Expected 4 interface endpoints: REST API, SCC, STS and Kinesis."
  }

  assert {
    condition     = aws_vpc_endpoint.interface["databricks-scc"].service_name == "com.amazonaws.vpce.ap-southeast-1.vpce-svc-0557367c6fc1a0c5c"
    error_message = "SCC endpoint service name is wrong for ap-southeast-1."
  }

  assert {
    condition     = alltrue([for e in aws_vpc_endpoint.interface : e.private_dns_enabled])
    error_message = "Private DNS must be on for all interface endpoints."
  }

  assert {
    condition     = databricks_mws_private_access_settings.this.public_access_enabled == true
    error_message = "The front-end stays public in this version."
  }

  assert {
    condition     = time_sleep.cross_account_propagation.create_duration == "30s"
    error_message = "Wait 30 seconds for IAM before Databricks checks the role."
  }
}

run "environment_creates_metastore" {
  command = plan

  variables {
    create_metastore = true
  }

  assert {
    condition     = length(databricks_metastore.this) == 1 && length(data.databricks_metastore.existing) == 0
    error_message = "Expected one new metastore."
  }

  assert {
    condition     = databricks_metastore.this[0].force_destroy == false
    error_message = "The metastore must not be force destroyed."
  }

  assert {
    condition     = databricks_metastore.this[0].owner == "acme_platform_admins"
    error_message = "The platform admins group must own the metastore."
  }

  assert {
    condition     = databricks_metastore.this[0].storage_root == null
    error_message = "The metastore must not have root storage."
  }
}

run "environment_with_compute" {
  command = plan

  variables {
    enable_compute = true
  }

  assert {
    condition     = length(module.compute) == 1
    error_message = "Expected one cluster when enable_compute is true."
  }
}

# T11: input checks

run "rejects_unknown_region" {
  command = plan

  variables {
    aws_region = "xx-east-9"
  }

  expect_failures = [var.aws_region]
}

run "rejects_bad_prefix" {
  command = plan

  variables {
    prefix = "Acme-Platform"
  }

  expect_failures = [var.prefix]
}

run "rejects_small_vpc" {
  command = plan

  variables {
    vpc_cidr = "10.20.0.0/24"
  }

  expect_failures = [var.vpc_cidr]
}

run "rejects_bad_account_id" {
  command = plan

  variables {
    databricks_account_id = "my-account"
  }

  expect_failures = [var.databricks_account_id]
}
