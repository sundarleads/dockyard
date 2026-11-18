locals {
  prefix               = "${var.prefix}-${var.env}"
  platform_admin_group = coalesce(var.platform_admin_group, "${var.prefix}_platform_admins")

  common_tags = {
    Platform    = var.prefix
    AppID       = var.app_id
    Environment = var.env
    ManagedBy   = "terraform"
    Accelerator = "dockyard"
  }

  # Databricks PrivateLink endpoint services for each region.
  # Check the values for the target region against the Databricks docs
  # (PrivateLink VPC endpoint services) before the first live run.
  privatelink_services = {
    "us-east-1"      = { workspace = "com.amazonaws.vpce.us-east-1.vpce-svc-09143d1e626de2f04", scc = "com.amazonaws.vpce.us-east-1.vpce-svc-00018a8c3ff62ffdf" }
    "us-east-2"      = { workspace = "com.amazonaws.vpce.us-east-2.vpce-svc-041dc2b4d7796b8d3", scc = "com.amazonaws.vpce.us-east-2.vpce-svc-090a8fab0d73e39a6" }
    "us-west-1"      = { workspace = "com.amazonaws.vpce.us-west-1.vpce-svc-09bb6ca26208063f2", scc = "com.amazonaws.vpce.us-west-1.vpce-svc-04cb91f9372b792fe" }
    "us-west-2"      = { workspace = "com.amazonaws.vpce.us-west-2.vpce-svc-0129f463fcfbc46c5", scc = "com.amazonaws.vpce.us-west-2.vpce-svc-0158114c0c730c3bb" }
    "ca-central-1"   = { workspace = "com.amazonaws.vpce.ca-central-1.vpce-svc-0205f197ec0e28d65", scc = "com.amazonaws.vpce.ca-central-1.vpce-svc-0c4e25bdbcbfbb684" }
    "eu-west-1"      = { workspace = "com.amazonaws.vpce.eu-west-1.vpce-svc-0da6ebf1461278016", scc = "com.amazonaws.vpce.eu-west-1.vpce-svc-09b4eb2bc775f4e8c" }
    "eu-west-2"      = { workspace = "com.amazonaws.vpce.eu-west-2.vpce-svc-01148c7cdc1d1326c", scc = "com.amazonaws.vpce.eu-west-2.vpce-svc-05279412bf5353a45" }
    "eu-west-3"      = { workspace = "com.amazonaws.vpce.eu-west-3.vpce-svc-008b9368d1d011f37", scc = "com.amazonaws.vpce.eu-west-3.vpce-svc-005b039dd0b5f857d" }
    "eu-central-1"   = { workspace = "com.amazonaws.vpce.eu-central-1.vpce-svc-081f78503812597f7", scc = "com.amazonaws.vpce.eu-central-1.vpce-svc-08e5dfca9572c85c4" }
    "ap-south-1"     = { workspace = "com.amazonaws.vpce.ap-south-1.vpce-svc-0dbfe5d9ee18d6411", scc = "com.amazonaws.vpce.ap-south-1.vpce-svc-03fd4d9b61414f3de" }
    "ap-southeast-1" = { workspace = "com.amazonaws.vpce.ap-southeast-1.vpce-svc-02535b257fc253ff4", scc = "com.amazonaws.vpce.ap-southeast-1.vpce-svc-0557367c6fc1a0c5c" }
    "ap-southeast-2" = { workspace = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0b87155ddd6954974", scc = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0b4a72e8f825495f6" }
    "ap-northeast-1" = { workspace = "com.amazonaws.vpce.ap-northeast-1.vpce-svc-02691fd610d24fd64", scc = "com.amazonaws.vpce.ap-northeast-1.vpce-svc-02aa633bda3edbec0" }
    "ap-northeast-2" = { workspace = "com.amazonaws.vpce.ap-northeast-2.vpce-svc-0babb9bde64f34d7e", scc = "com.amazonaws.vpce.ap-northeast-2.vpce-svc-0dc0e98a5800db5c4" }
    "sa-east-1"      = { workspace = "com.amazonaws.vpce.sa-east-1.vpce-svc-0bafcea8cdfe11b66", scc = "com.amazonaws.vpce.sa-east-1.vpce-svc-0e61564963be1b43f" }
  }

}

data "aws_caller_identity" "current" {}
