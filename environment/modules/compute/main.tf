# Use the newest long-term support runtime.
data "databricks_spark_version" "latest_lts" {
  long_term_support = true
}

resource "databricks_cluster" "default" {
  cluster_name            = "${var.name}-cluster"
  spark_version           = data.databricks_spark_version.latest_lts.id
  node_type_id            = var.node_type_id
  autotermination_minutes = 30

  # Single node, standard access mode, Unity Catalog.
  kind               = "CLASSIC_PREVIEW"
  is_single_node     = true
  data_security_mode = "DATA_SECURITY_MODE_STANDARD"

  custom_tags = var.custom_tags
}
