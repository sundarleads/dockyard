output "workspace_url" {
  description = "URL of the workspace."
  value       = databricks_mws_workspaces.this.workspace_url
}

output "workspace_id" {
  description = "ID of the workspace. Available after the metastore assignment."
  value       = databricks_mws_workspaces.this.workspace_id
  depends_on  = [databricks_metastore_assignment.this]
}
