variable "prefix" {
  type        = string
  description = "Short code of the platform owner, for example acme. Used at the start of all names that Dockyard creates."

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,11}$", var.prefix))
    error_message = "The prefix must have 2 to 12 characters: lowercase letters and digits, starting with a letter."
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region of the platform. The same region as the environment part."

  validation {
    condition     = can(regex("^[a-z]{2}(-gov)?-[a-z]+-[0-9]$", var.aws_region))
    error_message = "The aws_region must be an AWS region code, for example ap-southeast-1."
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

variable "workspace_url" {
  type        = string
  description = "URL of the workspace. Output of the environment part."

  validation {
    condition     = can(regex("^https://", var.workspace_url))
    error_message = "The workspace_url must start with https://."
  }
}

variable "metastore_id" {
  type        = string
  description = "ID of the Unity Catalog metastore. Output of the environment part."
}

variable "platform_admin_group" {
  type        = string
  description = "Platform admins group. Output of the environment part. null uses <prefix>_platform_admins."
  default     = null
}

variable "tag_steward_group" {
  type        = string
  description = "Account group that can assign the governed tags. Each agency adds its admins group to it. null uses <prefix>_tag_stewards."
  default     = null
}

variable "platform_catalog" {
  type        = string
  description = "Catalog that holds the shared ABAC functions. null uses <prefix>_platform."
  default     = null

  validation {
    condition     = var.platform_catalog == null || can(regex("^[a-z][a-z0-9_]{1,40}$", var.platform_catalog))
    error_message = "The platform_catalog must have 2 to 41 characters: lowercase letters, digits and underscores, starting with a letter."
  }
}

variable "create_governed_tags" {
  type        = bool
  description = "Governed tags are account-wide. true creates them (first platform in the account). false uses the tags that exist."
  default     = true
}

variable "governed_tags" {
  type = map(object({
    description = string
    values      = list(string)
  }))
  description = "Governed tags and their allowed values. The agency ABAC policies use sensitivity and personal_data."
  default = {
    sensitivity = {
      description = "Sensitivity of the data."
      values      = ["public", "internal", "restricted"]
    }
    personal_data = {
      description = "Type of personal data in a column."
      values      = ["nric", "name", "contact", "address", "other"]
    }
  }

  validation {
    condition     = contains(keys(var.governed_tags), "sensitivity") && contains(keys(var.governed_tags), "personal_data")
    error_message = "The governed_tags must contain sensitivity and personal_data."
  }

  validation {
    condition     = contains(var.governed_tags["sensitivity"].values, "restricted")
    error_message = "The sensitivity tag must allow the value restricted."
  }
}

variable "force_destroy_buckets" {
  type        = bool
  description = "true lets terraform destroy delete the platform bucket when it holds objects. Keep false for production."
  default     = false
}
