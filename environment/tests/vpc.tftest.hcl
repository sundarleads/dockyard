# Dockyard network tests (VPC module). Mock AWS provider only.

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

# T1: network with NAT

run "vpc_with_nat" {
  command = plan

  module {
    source = "./modules/vpc"
  }

  variables {
    name                 = "acme-prd"
    vpc_cidr             = "10.20.0.0/16"
    private_subnet_count = 2
    enable_nat           = true
    aws_region           = "ap-southeast-1"
  }

  assert {
    condition     = length(aws_subnet.private) == 2 && length(aws_subnet.endpoint) == 2
    error_message = "Expected 2 private subnets and 2 endpoint subnets."
  }

  assert {
    condition     = aws_subnet.private[0].cidr_block == "10.20.0.0/19" && aws_subnet.private[1].cidr_block == "10.20.32.0/19"
    error_message = "Private subnet CIDRs are wrong."
  }

  assert {
    condition     = aws_subnet.endpoint[0].cidr_block == "10.20.224.0/24" && aws_subnet.endpoint[1].cidr_block == "10.20.225.0/24"
    error_message = "Endpoint subnet CIDRs are wrong."
  }

  assert {
    condition     = aws_subnet.public[0].cidr_block == "10.20.240.0/24"
    error_message = "Public subnet CIDR is wrong."
  }

  assert {
    condition     = aws_subnet.private[0].availability_zone != aws_subnet.private[1].availability_zone
    error_message = "Private subnets must be in different availability zones."
  }

  assert {
    condition     = length(aws_internet_gateway.main) == 1 && length(aws_eip.nat) == 1 && length(aws_nat_gateway.main) == 1
    error_message = "Expected one internet gateway, one Elastic IP and one NAT gateway."
  }

  assert {
    condition     = aws_eip.nat[0].domain == "vpc"
    error_message = "The Elastic IP must be in the VPC domain."
  }

  assert {
    condition     = aws_route.private_nat[0].destination_cidr_block == "0.0.0.0/0"
    error_message = "The private route table needs a default route to the NAT gateway."
  }

  assert {
    condition     = length(aws_flow_log.vpc) == 1 && aws_flow_log.vpc[0].traffic_type == "ALL"
    error_message = "VPC flow logs must be on for all traffic by default."
  }

  assert {
    condition     = aws_cloudwatch_log_group.flow_logs[0].retention_in_days == 365
    error_message = "Keep the flow logs for 365 days by default."
  }

  assert {
    condition     = alltrue([for s in aws_subnet.private : s.map_public_ip_on_launch == false])
    error_message = "Private subnets must not give public IPs."
  }
}

run "vpc_without_nat" {
  command = plan

  module {
    source = "./modules/vpc"
  }

  variables {
    name                 = "acme-prd"
    vpc_cidr             = "10.20.0.0/16"
    private_subnet_count = 2
    enable_nat           = false
    aws_region           = "ap-southeast-1"
  }

  assert {
    condition     = length(aws_internet_gateway.main) == 0 && length(aws_eip.nat) == 0 && length(aws_nat_gateway.main) == 0 && length(aws_route.private_nat) == 0
    error_message = "No internet gateway, Elastic IP, NAT gateway or NAT route when enable_nat is false."
  }
}

run "vpc_six_subnets_small_vpc" {
  command = plan

  module {
    source = "./modules/vpc"
  }

  variables {
    name                 = "acme-prd"
    vpc_cidr             = "10.30.0.0/20"
    private_subnet_count = 6
    enable_nat           = true
    aws_region           = "ap-southeast-1"
  }

  assert {
    condition     = length(aws_subnet.private) == 6 && aws_subnet.private[5].cidr_block == "10.30.10.0/23"
    error_message = "Six /23 private subnets expected in a /20 VPC."
  }

  assert {
    condition     = aws_subnet.endpoint[5].cidr_block == "10.30.14.80/28" && aws_subnet.public[0].cidr_block == "10.30.15.0/28"
    error_message = "Endpoint and public subnets must be in the last block of the VPC."
  }

  assert {
    condition     = length(distinct([for s in aws_subnet.private : s.availability_zone])) == 6
    error_message = "Each private subnet must be in its own availability zone."
  }
}

run "vpc_rejects_seven_subnets" {
  command = plan

  module {
    source = "./modules/vpc"
  }

  variables {
    name                 = "acme-prd"
    vpc_cidr             = "10.20.0.0/16"
    private_subnet_count = 7
    enable_nat           = true
    aws_region           = "ap-southeast-1"
  }

  expect_failures = [var.private_subnet_count]
}
