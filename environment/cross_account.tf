# Cross-account IAM role. Databricks uses it to start clusters in this AWS
# account. The policies come from the provider data sources, so they follow
# the current Databricks requirements.

data "databricks_aws_assume_role_policy" "this" {
  provider    = databricks.mws
  external_id = var.databricks_account_id
}

data "databricks_aws_crossaccount_policy" "this" {
  provider    = databricks.mws
  policy_type = "customer"
}

resource "aws_iam_role" "cross_account" {
  name               = "${local.prefix}-databricks-cross-account"
  assume_role_policy = data.databricks_aws_assume_role_policy.this.json
}

resource "aws_iam_role_policy" "cross_account" {
  name   = "${local.prefix}-databricks-cross-account"
  role   = aws_iam_role.cross_account.id
  policy = data.databricks_aws_crossaccount_policy.this.json
}

# IAM changes take time to reach all AWS regions. Wait before Databricks
# checks the role.
resource "time_sleep" "cross_account_propagation" {
  depends_on      = [aws_iam_role_policy.cross_account]
  create_duration = "30s"
}

resource "databricks_mws_credentials" "cross_account" {
  provider         = databricks.mws
  credentials_name = "${local.prefix}-cross-account"
  role_arn         = aws_iam_role.cross_account.arn

  depends_on = [time_sleep.cross_account_propagation]
}
