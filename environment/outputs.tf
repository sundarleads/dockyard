output "workspace_url" {
  description = "URL of the workspace. Give it to the platform and agency parts."
  value       = module.workspace.workspace_url
}

output "workspace_id" {
  description = "ID of the workspace. Give it to the platform and agency parts."
  value       = module.workspace.workspace_id
}

output "metastore_id" {
  description = "ID of the Unity Catalog metastore of the region."
  value       = local.metastore_id
}

output "aws_account_id" {
  description = "AWS account ID of the platform."
  value       = data.aws_caller_identity.current.account_id
}

output "platform_admin_group" {
  description = "Name of the platform admins group."
  value       = databricks_group.platform_admins.display_name
}

output "root_bucket_name" {
  description = "Name of the workspace root bucket."
  value       = aws_s3_bucket.root.bucket
}

output "cross_account_role_arn" {
  description = "ARN of the cross-account IAM role."
  value       = aws_iam_role.cross_account.arn
}

output "nat_public_ip" {
  description = "Public IP of the NAT gateway. Null when NAT is off."
  value       = module.vpc.nat_public_ip
}

output "app_service_principal_application_id" {
  description = "Application ID of the app service principal."
  value       = databricks_service_principal.app.application_id
}
