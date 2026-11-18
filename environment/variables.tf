variable "prefix" {
  type        = string
  description = "Short code of the platform owner, for example acme. Used at the start of all names that Dockyard creates."

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,11}$", var.prefix))
    error_message = "The prefix must have 2 to 12 characters: lowercase letters and digits, starting with a letter."
  }
}

variable "env" {
  type        = string
  description = "Environment name, for example dev, uat or prd."

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.env))
    error_message = "The env must have 2 to 8 lowercase letters or digits."
  }
}

variable "app_id" {
  type        = string
  description = "Application ID. Used as a tag."

  validation {
    condition     = length(trimspace(var.app_id)) > 0
    error_message = "The app_id must not be empty."
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region of the workspace."

  validation {
    condition     = contains(keys(local.privatelink_services), var.aws_region)
    error_message = "This region is not in local.privatelink_services. Add the Databricks PrivateLink service names of the region to locals.tf."
  }
}

variable "databricks_account_id" {
  type        = string
  description = "Databricks account ID."

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.databricks_account_id))
    error_message = "The databricks_account_id must be a UUID."
  }
}

variable "deployer_application_id" {
  type        = string
  description = "Application ID (client ID) of the account service principal that runs Terraform. It becomes a member of the platform admins group. This is not a secret."

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.deployer_application_id))
    error_message = "The deployer_application_id must be a UUID."
  }
}

variable "admin_user_email" {
  type        = string
  description = "Email of the first platform admin. This person becomes a member of the platform admins group."

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.admin_user_email))
    error_message = "The admin_user_email must be an email address."
  }
}

variable "admin_display_name" {
  type        = string
  description = "Display name of the first platform admin."
}

variable "platform_admin_group" {
  type        = string
  description = "Name of the account group that administers the platform and owns all Unity Catalog objects. null uses <prefix>_platform_admins."
  default     = null
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR of the workspace VPC. Use a private range with a netmask from /16 to /20."
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && tonumber(split("/", var.vpc_cidr)[1]) >= 16 && tonumber(split("/", var.vpc_cidr)[1]) <= 20
    error_message = "The vpc_cidr must be a valid CIDR with a netmask from /16 to /20."
  }
}

variable "private_subnet_count" {
  type        = number
  description = "Number of private workspace subnets, one in each availability zone."
  default     = 2

  validation {
    condition     = var.private_subnet_count >= 2 && var.private_subnet_count <= 6
    error_message = "Databricks needs at least 2 subnets in different availability zones. This module supports up to 6."
  }
}

variable "enable_nat" {
  type        = bool
  description = "true gives the private subnets outbound internet access through a NAT gateway with an Elastic IP. The Databricks docs require outbound access. Set false only for a fully private design that you have tested."
  default     = true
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
}

variable "noncurrent_version_days" {
  type        = number
  description = "Days to keep old object versions in the buckets. Delta Lake keeps its own table history, so old S3 versions are only for recovery."
  default     = 30

  validation {
    condition     = var.noncurrent_version_days >= 1
    error_message = "The noncurrent_version_days must be 1 or more."
  }
}

variable "create_metastore" {
  type        = bool
  description = "true creates the Unity Catalog metastore of the region (first platform in the region only). false uses the metastore that exists in the region."
  default     = false
}

variable "force_destroy_buckets" {
  type        = bool
  description = "true lets terraform destroy delete the root bucket when it holds objects. Keep false for production."
  default     = false
}

variable "enable_compute" {
  type        = bool
  description = "true creates one single-node cluster. Agencies normally use serverless compute."
  default     = false
}

variable "node_type_id" {
  type        = string
  description = "Instance type of the optional cluster."
  default     = "m5d.large"
}
