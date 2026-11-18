# Credentials come from the environment only: AWS_PROFILE (or GitHub OIDC),
# DATABRICKS_CLIENT_ID and DATABRICKS_CLIENT_SECRET.

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Accelerator = "dockyard"
      Part        = "platform"
    }
  }
}

provider "databricks" {
  alias      = "mws"
  host       = "https://accounts.cloud.databricks.com"
  account_id = var.databricks_account_id
}

provider "databricks" {
  alias = "workspace"
  host  = var.workspace_url
}
