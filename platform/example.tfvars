# Dockyard platform: example values.
# Take workspace_url and metastore_id from the outputs of the environment part.

aws_region            = "ap-southeast-1"
databricks_account_id = "00000000-0000-0000-0000-000000000000"
workspace_url         = "https://dbc-00000000-0000.cloud.databricks.com"
metastore_id          = "11111111-2222-3333-4444-555555555555"

# Group, catalog and bucket names start with the prefix:
# acme_platform_admins, acme_tag_stewards, acme_platform
prefix = "acme"

# true only for the first platform in the Databricks account
create_governed_tags = true
