output "platform_catalog" {
  description = "Catalog that holds the shared ABAC functions. Give it to each agency."
  value       = databricks_catalog.platform.name
}

output "abac_function_names" {
  description = "Full names of the ABAC functions that scripts/create-abac-functions.sh creates."
  value       = local.function_names
}

output "tag_steward_group" {
  description = "Group that can assign governed tags. Give it to each agency."
  value       = databricks_group.tag_stewards.display_name
}

output "governed_tags" {
  description = "Governed tag keys and their values."
  value       = { for k, v in var.governed_tags : k => v.values }
}

output "sql_warehouse_id" {
  description = "ID of the platform SQL warehouse. scripts/create-abac-functions.sh uses it."
  value       = databricks_sql_endpoint.platform.id
}

output "platform_bucket_name" {
  description = "Name of the platform bucket."
  value       = module.storage.bucket_name
}
