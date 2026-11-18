terraform {
  required_version = ">= 1.11, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.70"
    }
    databricks = {
      source                = "databricks/databricks"
      version               = "~> 1.139"
      configuration_aliases = [databricks.mws, databricks.workspace]
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }
}
