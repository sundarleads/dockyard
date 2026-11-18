output "bucket_name" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_url" {
  description = "Root URL of the bucket, with a trailing slash."
  value       = "s3://${aws_s3_bucket.this.bucket}/"
}

output "iam_role_arn" {
  description = "ARN of the IAM role."
  value       = aws_iam_role.this.arn
}

output "storage_credential_name" {
  description = "Name of the storage credential."
  value       = databricks_storage_credential.this.name
}

output "external_location_name" {
  description = "Name of the external location."
  value       = databricks_external_location.this.name
}

output "external_location_url" {
  description = "URL of the external location."
  value       = databricks_external_location.this.url
}
