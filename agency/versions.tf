terraform {
  required_version = ">= 1.11, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.70"
    }
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.139"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }

  # Partial backend. Use one state file for each agency:
  #   terraform init \
  #     -backend-config="bucket=<state-bucket>" \
  #     -backend-config="region=<state-region>" \
  #     -backend-config="key=dockyard/agency/<agency_code>/<env>/terraform.tfstate"
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}
