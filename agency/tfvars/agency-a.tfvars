# Agency A on the shared platform (production)

prefix = "acme"

agency_code = "agency_a"
agency_name = "Agency A"
env         = "prd"
cost_centre = "cc-1001"

aws_account_id = "111122223333"
aws_region     = "ap-southeast-1"
kms_key_arn    = null

# From the environment outputs
databricks_account_id = "00000000-0000-0000-0000-000000000000"
workspace_url         = "https://dbc-00000000-0000.cloud.databricks.com"
workspace_ids         = [1234567890123456]

create_groups = false

# Databricks budgets are in USD (1,500 USD is about SGD 2,000)
monthly_budget_usd  = 1500
budget_alert_emails = ["agency-a-admins@example.com"]
