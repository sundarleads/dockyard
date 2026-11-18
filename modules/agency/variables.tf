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
  description = "Short code of the agency. Used in all names, for example agency_a."

  validation {
    condition     = length(var.agency_code) >= 2 && length(var.agency_code) <= 20 && can(regex("^[a-z][a-z0-9]*(_[a-z0-9]+)*$", var.agency_code))
    error_message = "The agency_code must have 2 to 20 characters: lowercase letters, digits and single underscores. It must start with a letter and must not end with an underscore."
  }
}

variable "agency_name" {
  type        = string
  description = "Display name of the agency, for example Agency A."

  validation {
    condition     = length(trimspace(var.agency_name)) > 0
    error_message = "The agency_name must not be empty."
  }
}

variable "env" {
  type        = string
  description = "Environment of the agency catalog."

  validation {
    condition     = contains(["dev", "uat", "prd"], var.env)
    error_message = "The env must be dev, uat or prd."
  }
}

variable "cost_centre" {
  type        = string
  description = "Cost centre of the agency. Used as a cost tag."

  validation {
    condition     = length(trimspace(var.cost_centre)) > 0
    error_message = "The cost_centre must not be empty."
  }
}

variable "aws_account_id" {
  type        = string
  description = "AWS account ID of the platform."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "The aws_account_id must have 12 digits."
  }
}

variable "kms_key_arn" {
  type        = string
  description = "ARN of a KMS key for the agency bucket. null uses SSE-S3 (AES256)."
  default     = null

  validation {
    condition     = var.kms_key_arn == null || can(regex("^arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:key/[0-9a-f-]{36}$", var.kms_key_arn))
    error_message = "The kms_key_arn must be null or a KMS key ARN."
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

variable "workspace_ids" {
  type        = list(number)
  description = "Workspaces that can use the agency catalog and storage."

  validation {
    condition     = length(var.workspace_ids) > 0
    error_message = "Give at least one workspace ID."
  }
}

variable "platform_admin_group" {
  type        = string
  description = "Platform admins group. It owns all objects of the agency."
}

variable "platform_catalog" {
  type        = string
  description = "Catalog that holds the shared ABAC functions."
}

variable "tag_steward_group" {
  type        = string
  description = "Group that can assign governed tags. The agency admins group becomes a member."
}

variable "create_groups" {
  type        = bool
  description = "true creates the agency groups. false uses groups that exist, for example from the identity provider."
  default     = false
}

variable "monthly_budget_usd" {
  type        = number
  description = "Monthly budget alert in US dollars (list price). null creates no alert."
  default     = null

  validation {
    condition     = var.monthly_budget_usd == null || try(var.monthly_budget_usd > 0, false)
    error_message = "The monthly_budget_usd must be null or more than 0."
  }
}

variable "budget_alert_emails" {
  type        = list(string)
  description = "Email addresses for the budget alert."
  default     = []

  validation {
    condition     = alltrue([for e in var.budget_alert_emails : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "Each budget alert email must be an email address."
  }

  validation {
    condition     = var.monthly_budget_usd == null || length(var.budget_alert_emails) > 0
    error_message = "Give at least one budget alert email when monthly_budget_usd is set."
  }
}

variable "force_destroy_bucket" {
  type        = bool
  description = "true lets terraform destroy delete the agency bucket when it holds objects. Keep false for production."
  default     = false
}
