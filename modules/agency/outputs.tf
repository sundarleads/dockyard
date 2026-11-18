output "catalog_name" {
  description = "Name of the agency catalog."
  value       = databricks_catalog.this.name
}

output "schema_names" {
  description = "Full names of the agency schemas."
  value       = [for s in local.schemas : "${databricks_catalog.this.name}.${s}"]
}

output "landing_volume_path" {
  description = "Path of the landing volume."
  value       = "/Volumes/${databricks_catalog.this.name}/bronze/${databricks_volume.landing.name}"
}

output "bucket_name" {
  description = "Name of the agency S3 bucket."
  value       = module.storage.bucket_name
}

output "iam_role_arn" {
  description = "ARN of the agency IAM role for Unity Catalog."
  value       = module.storage.iam_role_arn
}

output "storage_credential_name" {
  description = "Name of the agency storage credential."
  value       = module.storage.storage_credential_name
}

output "external_location_url" {
  description = "URL of the agency external location."
  value       = module.storage.external_location_url
}

output "group_names" {
  description = "Names of the agency groups."
  value       = local.group_names
}

output "budget_policy_id" {
  description = "ID of the agency serverless budget policy."
  value       = databricks_budget_policy.this.policy_id
}

output "abac_policy_names" {
  description = "Names of the agency ABAC policies."
  value       = [databricks_policy_info.mask_personal_data.name, databricks_policy_info.filter_restricted.name]
}

output "resource_summary" {
  description = "What Dockyard creates for this agency. For the README and the video."
  value = {
    "1 storage" = {
      s3_bucket          = module.storage.bucket_name
      iam_role           = local.role_name
      storage_credential = module.storage.storage_credential_name
      external_location  = module.storage.external_location_name
    }
    "2 catalog" = {
      catalog        = databricks_catalog.this.name
      schemas        = local.schemas
      landing_volume = "bronze.landing"
    }
    "3 groups"          = values(local.group_names)
    "4 grants"          = { for k, v in local.catalog_privileges : local.group_names[k] => length(v) }
    "5 abac_policies"   = [databricks_policy_info.mask_personal_data.name, databricks_policy_info.filter_restricted.name]
    "6 budget_policy"   = databricks_budget_policy.this.policy_name
    "7 workspace_binds" = length(local.bindings)
  }
}
