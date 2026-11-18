output "catalog_name" {
  description = "Name of the agency catalog."
  value       = module.agency.catalog_name
}

output "landing_volume_path" {
  description = "Path of the landing volume."
  value       = module.agency.landing_volume_path
}

output "bucket_name" {
  description = "Name of the agency S3 bucket."
  value       = module.agency.bucket_name
}

output "group_names" {
  description = "Names of the agency groups."
  value       = module.agency.group_names
}

output "abac_policy_names" {
  description = "Names of the agency ABAC policies."
  value       = module.agency.abac_policy_names
}

output "budget_policy_id" {
  description = "ID of the agency serverless budget policy."
  value       = module.agency.budget_policy_id
}

output "resource_summary" {
  description = "What Dockyard creates for this agency."
  value       = module.agency.resource_summary
}
