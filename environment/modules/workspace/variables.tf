variable "databricks_account_id" {
  type        = string
  description = "Databricks account ID."
}

variable "workspace_name" {
  type        = string
  description = "Name of the workspace."
}

variable "aws_region" {
  type        = string
  description = "AWS region of the workspace."
}

variable "credentials_id" {
  type        = string
  description = "ID of the Databricks credential configuration (cross-account role)."
}

variable "storage_configuration_id" {
  type        = string
  description = "ID of the Databricks storage configuration (root bucket)."
}

variable "network_id" {
  type        = string
  description = "ID of the Databricks network configuration."
}

variable "private_access_settings_id" {
  type        = string
  description = "ID of the Databricks private access settings."
}

variable "metastore_id" {
  type        = string
  description = "ID of the Unity Catalog metastore to assign."
}

variable "custom_tags" {
  type        = map(string)
  description = "Tags for the AWS resources that Databricks creates for the workspace."
  default     = {}
}
