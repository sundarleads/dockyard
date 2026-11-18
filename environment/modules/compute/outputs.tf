output "cluster_id" {
  description = "ID of the cluster."
  value       = databricks_cluster.default.id
}

output "spark_version" {
  description = "Runtime version of the cluster."
  value       = data.databricks_spark_version.latest_lts.id
}
