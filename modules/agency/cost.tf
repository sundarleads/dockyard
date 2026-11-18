# Serverless budget policy: it puts the agency cost tags on all serverless
# usage of the agency users. Budget policies do not tag classic compute.
resource "databricks_budget_policy" "this" {
  provider = databricks.mws

  policy_name           = "${local.catalog_name}_serverless"
  binding_workspace_ids = var.workspace_ids
  custom_tags           = [for k, v in local.tags : { key = k, value = v }]
}

# Admins manage the policy. Engineers and analysts use it.
resource "databricks_access_control_rule_set" "budget_policy" {
  provider = databricks.mws
  name     = "accounts/${var.databricks_account_id}/budgetPolicies/${databricks_budget_policy.this.policy_id}/ruleSets/default"

  grant_rules {
    principals = [local.group_acls["admins"]]
    role       = "roles/budgetPolicy.manager"
  }

  grant_rules {
    principals = [local.group_acls["engineers"], local.group_acls["analysts"]]
    role       = "roles/budgetPolicy.user"
  }
}

# Optional monthly budget alert on the agency cost tags.
resource "databricks_budget" "this" {
  count    = var.monthly_budget_usd == null ? 0 : 1
  provider = databricks.mws

  display_name = "${local.catalog_name}_monthly"

  alert_configurations {
    time_period        = "MONTH"
    trigger_type       = "CUMULATIVE_SPENDING_EXCEEDED"
    quantity_type      = "LIST_PRICE_DOLLARS_USD"
    quantity_threshold = tostring(var.monthly_budget_usd)

    dynamic "action_configurations" {
      for_each = toset(var.budget_alert_emails)
      content {
        action_type = "EMAIL_NOTIFICATION"
        target      = action_configurations.value
      }
    }
  }

  filter {
    tags {
      key = "agency"
      value {
        operator = "IN"
        values   = [var.agency_code]
      }
    }

    tags {
      key = "env"
      value {
        operator = "IN"
        values   = [var.env]
      }
    }
  }
}
