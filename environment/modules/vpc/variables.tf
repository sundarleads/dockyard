variable "name" {
  type        = string
  description = "Name prefix of the network resources."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block of the VPC."
}

variable "private_subnet_count" {
  type        = number
  description = "Number of private subnets, one in each availability zone (2 to 6)."
  default     = 2

  validation {
    condition     = var.private_subnet_count >= 2 && var.private_subnet_count <= 6
    error_message = "Databricks needs at least 2 subnets in different availability zones. This module supports up to 6."
  }
}

variable "enable_nat" {
  type        = bool
  description = "Create the internet gateway, Elastic IP and NAT gateway."
  default     = true
}

variable "aws_region" {
  type        = string
  description = "AWS region."
}

variable "enable_flow_logs" {
  type        = bool
  description = "Send VPC flow logs to CloudWatch Logs."
  default     = true
}

variable "flow_logs_retention_days" {
  type        = number
  description = "Days to keep the VPC flow logs."
  default     = 365

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_logs_retention_days)
    error_message = "The flow_logs_retention_days must be a value that CloudWatch Logs accepts, for example 365."
  }
}

variable "flow_logs_kms_key_arn" {
  type        = string
  description = "KMS key ARN for the flow log group. null uses the CloudWatch Logs default encryption."
  default     = null
}
