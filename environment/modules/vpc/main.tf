data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:The module takes the first N zones in name order. A new zone does not change the subnets that exist.
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.private_subnet_count)

  # The VPC is cut into 8 equal blocks. Blocks 0 to 5 are for the private
  # workspace subnets. Block 7 is cut again into 32 small subnets for the
  # VPC endpoints (slots 0 to 5) and the public NAT subnet (slot 16).
  small_block = cidrsubnet(var.vpc_cidr, 3, 7)

  private_cidrs  = [for i in range(var.private_subnet_count) : cidrsubnet(var.vpc_cidr, 3, i)]
  endpoint_cidrs = [for i in range(var.private_subnet_count) : cidrsubnet(local.small_block, 5, i)]
  public_cidr    = cidrsubnet(local.small_block, 5, 16)
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name}-vpc" }
}

# Remove all rules from the default security group, so that nothing uses it.
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.name}-default-sg-unused" }
}

# Private workspace subnets, one in each availability zone.
resource "aws_subnet" "private" {
  count                                       = var.private_subnet_count
  vpc_id                                      = aws_vpc.main.id
  cidr_block                                  = local.private_cidrs[count.index]
  availability_zone                           = local.azs[count.index]
  map_public_ip_on_launch                     = false
  enable_resource_name_dns_a_record_on_launch = true

  tags = { Name = "${var.name}-private-${count.index + 1}" }
}

# Subnets for the interface VPC endpoints, one in each availability zone.
resource "aws_subnet" "endpoint" {
  count                   = var.private_subnet_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = local.endpoint_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = { Name = "${var.name}-endpoint-${count.index + 1}" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.name}-private-rt" }
}

resource "aws_route_table_association" "private" {
  count          = var.private_subnet_count
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# The endpoint subnets have only the local VPC route.
resource "aws_route_table" "endpoint" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.name}-endpoint-rt" }
}

resource "aws_route_table_association" "endpoint" {
  count          = var.private_subnet_count
  subnet_id      = aws_subnet.endpoint[count.index].id
  route_table_id = aws_route_table.endpoint.id
}

# Outbound internet access: internet gateway, public subnet, Elastic IP and
# NAT gateway. One NAT gateway in the first availability zone.
resource "aws_internet_gateway" "main" {
  count  = var.enable_nat ? 1 : 0
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "public" {
  count                   = var.enable_nat ? 1 : 0
  vpc_id                  = aws_vpc.main.id
  cidr_block              = local.public_cidr
  availability_zone       = local.azs[0]
  map_public_ip_on_launch = false

  tags = { Name = "${var.name}-public-nat" }
}

resource "aws_route_table" "public" {
  count  = var.enable_nat ? 1 : 0
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route" "public_internet" {
  count                  = var.enable_nat ? 1 : 0
  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main[0].id
}

resource "aws_route_table_association" "public" {
  count          = var.enable_nat ? 1 : 0
  subnet_id      = aws_subnet.public[0].id
  route_table_id = aws_route_table.public[0].id
}

resource "aws_eip" "nat" {
  count  = var.enable_nat ? 1 : 0
  domain = "vpc"

  tags = { Name = "${var.name}-nat-eip" }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  count         = var.enable_nat ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id

  tags = { Name = "${var.name}-nat" }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route" "private_nat" {
  count                  = var.enable_nat ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[0].id
}

# S3 traffic stays inside AWS.
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = { Name = "${var.name}-s3-gateway-endpoint" }
}

# Workspace security group, from the Databricks customer-managed VPC docs.
resource "aws_security_group" "workspace" {
  #checkov:skip=CKV2_AWS_5:Databricks attaches this group to the cluster instances through the network configuration (databricks_mws_networks).
  name        = "${var.name}-workspace-sg"
  description = "Databricks workspace security group"
  vpc_id      = aws_vpc.main.id

  dynamic "ingress" {
    for_each = ["tcp", "udp"]
    content {
      description = "Internode communication (${ingress.value})"
      protocol    = ingress.value
      from_port   = 0
      to_port     = 65535
      self        = true
    }
  }

  dynamic "egress" {
    for_each = ["tcp", "udp"]
    content {
      description = "Internode communication (${egress.value})"
      protocol    = egress.value
      from_port   = 0
      to_port     = 65535
      self        = true
    }
  }

  # 443: Databricks, cloud services and libraries. 2443: FIPS.
  # 5432: Lakebase. 6666: secure cluster connectivity.
  # 8443 to 8451: control plane, Unity Catalog lineage and logging, reserved.
  dynamic "egress" {
    for_each = local.workspace_egress_ports
    content {
      description = "Databricks control plane (${egress.key})"
      protocol    = "tcp"
      from_port   = egress.value[0]
      to_port     = egress.value[1]
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  tags = { Name = "${var.name}-workspace-sg" }
}

# Security group for the interface VPC endpoints. It accepts traffic from
# the workspace security group only.
resource "aws_security_group" "endpoint" {
  name        = "${var.name}-endpoint-sg"
  description = "Databricks and AWS interface VPC endpoints"
  vpc_id      = aws_vpc.main.id

  dynamic "ingress" {
    for_each = local.endpoint_ingress_ports
    content {
      description     = "From the workspace (${ingress.key})"
      protocol        = "tcp"
      from_port       = ingress.value[0]
      to_port         = ingress.value[1]
      security_groups = [aws_security_group.workspace.id]
    }
  }

  egress {
    description     = "Return traffic to the workspace"
    protocol        = "tcp"
    from_port       = 0
    to_port         = 65535
    security_groups = [aws_security_group.workspace.id]
  }

  tags = { Name = "${var.name}-endpoint-sg" }
}

locals {
  workspace_egress_ports = {
    "443"       = [443, 443]
    "2443"      = [2443, 2443]
    "5432"      = [5432, 5432]
    "6666"      = [6666, 6666]
    "8443-8451" = [8443, 8451]
  }

  endpoint_ingress_ports = {
    "443"       = [443, 443]
    "2443"      = [2443, 2443]
    "6666"      = [6666, 6666]
    "8443-8451" = [8443, 8451]
  }
}

# VPC flow logs to CloudWatch Logs, for network audits.
resource "aws_cloudwatch_log_group" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0
  #checkov:skip=CKV_AWS_158:KMS for the log group is optional (flow_logs_kms_key_arn). The default uses CloudWatch Logs encryption.

  name              = "/dockyard/${var.name}/vpc-flow-logs"
  retention_in_days = var.flow_logs_retention_days
  kms_key_id        = var.flow_logs_kms_key_arn

  tags = { Name = "${var.name}-vpc-flow-logs" }
}

data "aws_iam_policy_document" "flow_logs_assume" {
  count = var.enable_flow_logs ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "flow_logs_write" {
  count = var.enable_flow_logs ? 1 : 0

  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams",
    ]
    resources = ["${aws_cloudwatch_log_group.flow_logs[0].arn}:*"]
  }
}

resource "aws_iam_role" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name               = "${var.name}-vpc-flow-logs"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume[0].json
}

resource "aws_iam_role_policy" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name   = "${var.name}-vpc-flow-logs"
  role   = aws_iam_role.flow_logs[0].id
  policy = data.aws_iam_policy_document.flow_logs_write[0].json
}

resource "aws_flow_log" "vpc" {
  count = var.enable_flow_logs ? 1 : 0

  vpc_id          = aws_vpc.main.id
  traffic_type    = "ALL"
  log_destination = aws_cloudwatch_log_group.flow_logs[0].arn
  iam_role_arn    = aws_iam_role.flow_logs[0].arn

  tags = { Name = "${var.name}-vpc-flow-log" }
}
