# Dockyard environment: example values.
# Copy to terraform.tfvars for local runs. Git does not track *.tfvars files
# except the examples.
# Credentials are not in this file. Set AWS_PROFILE, DATABRICKS_CLIENT_ID and
# DATABRICKS_CLIENT_SECRET in your shell.

prefix = "acme"
env    = "prd"
app_id = "0001"

aws_region = "ap-southeast-1"

databricks_account_id   = "00000000-0000-0000-0000-000000000000"
deployer_application_id = "11111111-1111-1111-1111-111111111111"

admin_user_email   = "platform-admin@example.com"
admin_display_name = "Platform Admin"

vpc_cidr             = "10.20.0.0/16"
private_subnet_count = 2
enable_nat           = true

# true only for the first platform in a region
create_metastore = false

enable_compute = false
