variable "aws_account_id" {
  type        = string
  description = "AWS account ID of the bucket and the role."
}

variable "bucket_name" {
  type        = string
  description = "Name of the S3 bucket."
}

variable "role_name" {
  type        = string
  description = "Name of the IAM role for Unity Catalog."
}

variable "credential_name" {
  type        = string
  description = "Name of the Unity Catalog storage credential."
}

variable "location_name" {
  type        = string
  description = "Name of the Unity Catalog external location."
}

variable "owner" {
  type        = string
  description = "Owner (group name) of the credential and the location."
}

variable "isolated" {
  type        = bool
  description = "true makes the credential and the location usable only from the workspaces that are bound to them."
  default     = true
}

variable "kms_key_arn" {
  type        = string
  description = "ARN of a KMS key for the bucket. null uses SSE-S3 (AES256)."
  default     = null
}

variable "force_destroy" {
  type        = bool
  description = "true lets terraform destroy delete the bucket when it holds objects."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags for the bucket and the role."
  default     = {}
}

variable "noncurrent_version_days" {
  type        = number
  description = "Days to keep old object versions. Delta Lake keeps its own table history, so old S3 versions are only for recovery."
  default     = 30

  validation {
    condition     = var.noncurrent_version_days >= 1
    error_message = "The noncurrent_version_days must be 1 or more."
  }
}
