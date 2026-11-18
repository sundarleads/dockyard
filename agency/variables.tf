# The module checks each value. See modules/agency/variables.tf.

variable "prefix" {
  type        = string
  description = "Short code of the platform owner, for example acme. Used at the start of all names that Dockyard creates."

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,11}$", var.prefix))
    error_message = "The prefix must have 2 to 12 characters: lowercase letters and digits, starting with a letter."
  }
}

variable "agency_code" {
  type        = string
  description = "Short code of the agency, for example agency_a."
}

variable "agency_name" {
  type        = string
  description = "Display name of the agency."
}

variable "env" {
  type        = string
  description = "Environment: dev, uat or prd."
}

variable "cost_centre" {
  type        = string
  description = "Cost centre of the agency."
}

variable "aws_account_id" {
  type        = string
  description = "AWS account ID of the platform."
}

variable "aws_region" {
  type        = string
  description = "AWS region of the platform."
}

variable "kms_key_arn" {
  type        = string
  description = "KMS key ARN for the agency bucket. null uses SSE-S3."
  default     = null
}

variable "databricks_account_id" {
  type        = string
  description = "Databricks account ID."
}

variable "workspace_url" {
  type        = string
  description = "URL of the workspace. Output of the environment part."

  validation {
    condition     = can(regex("^https://", var.workspace_url))
    error_message = "The workspace_url must start with https://."
  }
}

variable "workspace_ids" {
  type        = list(number)
  description = "Workspaces of the agency. Output of the environment part."
}

variable "platform_admin_group" {
  type        = string
  description = "Platform admins group. null uses <prefix>_platform_admins."
  default     = null
}

variable "platform_catalog" {
  type        = string
  description = "Catalog of the ABAC functions. Output of the platform part. null uses <prefix>_platform."
  default     = null
}

variable "tag_steward_group" {
  type        = string
  description = "Group that can assign governed tags. Output of the platform part. null uses <prefix>_tag_stewards."
  default     = null
}

variable "create_groups" {
  type        = bool
  description = "true creates the agency groups. false looks them up."
  default     = false
}

variable "monthly_budget_usd" {
  type        = number
  description = "Monthly budget alert in US dollars. null creates no alert."
  default     = null
}

variable "budget_alert_emails" {
  type        = list(string)
  description = "Email addresses for the budget alert."
  default     = []
}

variable "force_destroy_bucket" {
  type        = bool
  description = "true lets terraform destroy delete the agency bucket when it holds objects."
  default     = false
}
