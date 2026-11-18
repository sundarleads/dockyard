module "vpc" {
  source = "./modules/vpc"

  name                 = local.prefix
  vpc_cidr             = var.vpc_cidr
  private_subnet_count = var.private_subnet_count
  enable_nat           = var.enable_nat
  aws_region           = var.aws_region

  enable_flow_logs         = var.enable_flow_logs
  flow_logs_retention_days = var.flow_logs_retention_days
}

# Interface endpoints. All of them are in the endpoint subnets and use the
# endpoint security group.
locals {
  interface_endpoints = {
    databricks-rest-api = local.privatelink_services[var.aws_region].workspace
    databricks-scc      = local.privatelink_services[var.aws_region].scc
    sts                 = "com.amazonaws.${var.aws_region}.sts"
    kinesis-streams     = "com.amazonaws.${var.aws_region}.kinesis-streams"
  }
}

resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoints

  vpc_id              = module.vpc.vpc_id
  service_name        = each.value
  vpc_endpoint_type   = "Interface"
  subnet_ids          = module.vpc.endpoint_subnet_ids
  security_group_ids  = [module.vpc.endpoint_sg_id]
  private_dns_enabled = true

  tags = { Name = "${local.prefix}-vpce-${each.key}" }
}

# Register the two Databricks endpoints with the Databricks account.
resource "databricks_mws_vpc_endpoint" "rest_api" {
  provider            = databricks.mws
  account_id          = var.databricks_account_id
  vpc_endpoint_name   = "${local.prefix}-databricks-rest-api"
  region              = var.aws_region
  aws_vpc_endpoint_id = aws_vpc_endpoint.interface["databricks-rest-api"].id
}

resource "databricks_mws_vpc_endpoint" "scc" {
  provider            = databricks.mws
  account_id          = var.databricks_account_id
  vpc_endpoint_name   = "${local.prefix}-databricks-scc"
  region              = var.aws_region
  aws_vpc_endpoint_id = aws_vpc_endpoint.interface["databricks-scc"].id
}

# Register the customer-managed VPC with Databricks (back-end PrivateLink).
resource "databricks_mws_networks" "this" {
  provider           = databricks.mws
  account_id         = var.databricks_account_id
  network_name       = "${local.prefix}-network"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.vpc.workspace_sg_id]

  vpc_endpoints {
    dataplane_relay = [databricks_mws_vpc_endpoint.scc.vpc_endpoint_id]
    rest_api        = [databricks_mws_vpc_endpoint.rest_api.vpc_endpoint_id]
  }
}

# The front-end stays on the public internet.
resource "databricks_mws_private_access_settings" "this" {
  provider                     = databricks.mws
  private_access_settings_name = "${local.prefix}-pas"
  region                       = var.aws_region
  public_access_enabled        = true
  private_access_level         = "ACCOUNT"
}
