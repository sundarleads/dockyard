# Credentials come from the environment only.
# AWS: AWS_PROFILE, or GitHub OIDC in CI.
# Databricks: DATABRICKS_CLIENT_ID and DATABRICKS_CLIENT_SECRET of the
# account service principal (OAuth machine-to-machine).

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

# Account level: workspaces, network, identities, metastore.
provider "databricks" {
  alias      = "mws"
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
}

# Workspace level: only for the optional cluster.
provider "databricks" {
  alias = "workspace"
  host  = module.workspace.workspace_url
}
