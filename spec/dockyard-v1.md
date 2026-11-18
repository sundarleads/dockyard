# Dockyard: design spec

Design spec for Dockyard version 1.

## 1. Purpose

Dockyard sets up a Databricks platform on AWS and onboards agencies onto it with Unity Catalog. It has three parts:

| Part | Runs | Creates |
|---|---|---|
| `environment` | One time for each platform | VPC, subnets, NAT gateway and Elastic IP, flow logs, PrivateLink, cross-account role, root storage, workspace, metastore assignment, `acme_platform_admins`. |
| `platform` | One time for each region | Governed tags, `acme_tag_stewards`, platform catalog, SQL warehouse, the ABAC functions (script). |
| `modules/agency` | One time for each agency | Storage, catalog, groups, grants, tags, ABAC policies, budget policy, isolation. |

To onboard an agency, write one tfvars file and run one `terraform apply`.

## 2. Common rules

- Terraform `>= 1.11, < 2.0`. Databricks provider `~> 1.139`. AWS provider `~> 6.70`. `time` provider `~> 0.13`.
- Credentials come from the environment only: `AWS_PROFILE` (or GitHub OIDC in CI), `DATABRICKS_CLIENT_ID`, `DATABRICKS_CLIENT_SECRET`. No file holds a secret.
- One account service principal runs all three parts. The environment part adds it to `acme_platform_admins` (input `deployer_application_id`).
- State: S3 backend with `use_lockfile = true`. The bucket, region and key come from `-backend-config` at `terraform init`. One state for the environment, one for the platform, one for each agency.
- `acme_platform_admins` owns all Unity Catalog objects. No object stays owned by a person.

## 3. Environment part

Inputs: `prefix` (2 to 12 lowercase letters and digits, for example `acme`), `env`, `app_id`, `aws_region`, `databricks_account_id`, `deployer_application_id`, `admin_user_email`, `admin_display_name`, `platform_admin_group` (default `<prefix>_platform_admins`), `vpc_cidr` (/16 to /20), `private_subnet_count` (2 to 6), `enable_nat` (default `true`), `enable_flow_logs` (default `true`), `flow_logs_retention_days` (default 365), `noncurrent_version_days` (default 30), `create_metastore` (default `false`), `force_destroy_buckets` (default `false`), `enable_compute` (default `false`).

Subnet layout: the VPC is cut into 8 blocks. Blocks 0 to 5 are private subnets. Block 7 holds the endpoint subnets (one for each AZ) and the public NAT subnet.

| Group | Resources | Main settings |
|---|---|---|
| Network | `aws_vpc`, `aws_default_security_group` (no rules), private and endpoint subnets (one for each AZ), public subnet, `aws_internet_gateway`, `aws_eip`, `aws_nat_gateway`, route tables | Private default route to the NAT gateway when `enable_nat = true`. Endpoint subnets have the local route only. |
| Flow logs | `aws_flow_log`, `aws_cloudwatch_log_group`, `aws_iam_role` | All traffic. Kept 365 days by default. |
| Endpoints | S3 gateway endpoint. Interface endpoints for the REST API, SCC relay, STS, Kinesis | Interface endpoints in the endpoint subnet, with an endpoint security group that accepts traffic from the workspace security group. |
| Security groups | Workspace and endpoint security groups | Workspace: self traffic (TCP and UDP), egress 443, 2443, 5432, 6666, 8443 to 8451. Endpoint: ingress from the workspace group only. |
| Databricks network | `databricks_mws_vpc_endpoint`, `databricks_mws_networks`, `databricks_mws_private_access_settings` | Back-end PrivateLink. Public front-end. |
| Cross-account | `aws_iam_role`, `aws_iam_role_policy`, `time_sleep`, `databricks_mws_credentials` | Policies from `databricks_aws_assume_role_policy` and `databricks_aws_crossaccount_policy`. |
| Root storage | `aws_s3_bucket` and its settings, `aws_s3_bucket_policy`, `databricks_mws_storage_configurations` | Name `<prefix>-<env>-databricks-root-<aws_account_id>`. Encrypted, versioned, lifecycle rule, public access blocked, `BucketOwnerEnforced`. |
| Metastore | `databricks_metastore` (when `create_metastore`), or data `databricks_metastore` | No `storage_root`. `force_destroy = false`. Owner `acme_platform_admins`. |
| Workspace | `databricks_mws_workspaces`, `databricks_metastore_assignment` | |
| Admins | `databricks_group` `acme_platform_admins`, `databricks_user`, `databricks_group_member`, `databricks_service_principal`, `databricks_mws_permission_assignment` | The first admin and the deployer join the group. The group gets `ADMIN`. The app service principal gets `USER`. |
| Compute | `databricks_cluster` (when `enable_compute`) | Single node, `DATA_SECURITY_MODE_STANDARD`. |

Outputs: `workspace_id`, `workspace_url`, `metastore_id`, `aws_account_id`, `platform_admin_group`, `root_bucket_name`, `cross_account_role_arn`, `nat_public_ip`, `app_service_principal_application_id`.

## 4. Platform part

- Inputs: `prefix`, `aws_region`, `databricks_account_id`, `workspace_url`, `metastore_id`, `platform_admin_group`, `tag_steward_group`, `platform_catalog`, `create_governed_tags` (default `true`), `governed_tags`, `force_destroy_buckets`.
- `databricks_grant` on the metastore gives `acme_platform_admins` `CREATE_CATALOG`, `CREATE_EXTERNAL_LOCATION` and `CREATE_STORAGE_CREDENTIAL`. It changes only the grants of this group.
- Storage: module `uc_storage` with bucket `acme-platform-<region>-<aws_account_id>`, open to all workspaces.
- Governed tags (`databricks_tag_policy`): `sensitivity` with `public`, `internal`, `restricted`. `personal_data` with `nric`, `name`, `contact`, `address`, `other`.
- `tag_steward_group` gets `roles/tagPolicy.assigner` on each governed tag (`databricks_access_control_rule_set`). Each agency adds its admins group to `tag_steward_group`, so the platform part does not change for a new agency.
- Catalog `platform_catalog` (open) with schema `governance`. `account users` get `USE_CATALOG`, `USE_SCHEMA` and `EXECUTE`.
- Serverless SQL warehouse `acme-platform-sql` (2X-Small, stops after 10 minutes). `acme_platform_admins` gets `CAN_MANAGE`.
- Governed tags are account-wide. In a second region, set `create_governed_tags = false`.
- ABAC functions `governance.mask_personal_data(value STRING) RETURNS STRING` and `governance.filter_restricted() RETURNS BOOLEAN`. Terraform cannot create SQL functions, so `scripts/create-abac-functions.sh` creates them with the Databricks CLI and gives ownership to `acme_platform_admins`. The SQL is inline in the script. The script checks its inputs.

## 5. Agency module inputs

| Input | Rule | Example |
|---|---|---|
| `prefix` | Lowercase letters and digits. 2 to 12 characters. Starts with a letter. | `acme` |
| `agency_code` | Lowercase letters, digits, `_`. 2 to 20 characters. Starts with a letter. | `agency_a` |
| `agency_name` | Not empty. | `Agency A` |
| `env` | `dev`, `uat` or `prd`. | `prd` |
| `cost_centre` | Not empty. | `cc-1001` |
| `aws_account_id` | 12 digits. | `111122223333` |
| `aws_region` | AWS region code. | `ap-southeast-1` |
| `kms_key_arn` | `null` (SSE-S3) or a KMS key ARN. | `null` |
| `databricks_account_id` | UUID. From the environment part. | |
| `workspace_url` | From the environment output. | |
| `workspace_ids` | One or more. From the environment output. | `[1234567890123456]` |
| `platform_admin_group`, `platform_catalog`, `tag_steward_group` | Optional in `agency/`. null uses `<prefix>_platform_admins`, `<prefix>_platform`, `<prefix>_tag_stewards`. The module needs the values. | `null` |
| `create_groups` | `false` looks up groups from the identity provider. `true` creates them. Default `false`. | `false` |
| `monthly_budget_usd` | `null` (no alert) or more than 0. US dollars, list price. | `1500` |
| `budget_alert_emails` | Required when `monthly_budget_usd` is set. | |
| `force_destroy_bucket` | Default `false`. | `false` |

## 6. Naming rules

All names start with `prefix`, the short code of the platform owner. The examples use `acme`. `<a>` is `agency_code`. `<e>` is `env`. `<a->` is `agency_code` with `_` changed to `-`.

| Object | Name | Example |
|---|---|---|
| Catalog and schemas | `<a>_<e>` with `bronze`, `silver`, `gold` | `agency_a_prd.gold` |
| Landing volume | `bronze.landing` | `/Volumes/agency_a_prd/bronze/landing` |
| S3 bucket | `<prefix>-<a->-<e>-<aws_account_id>` | `acme-agency-a-prd-111122223333` |
| IAM role | `<prefix>-<a->-<e>-uc` | `acme-agency-a-prd-uc` |
| Credential, location | `<a>_<e>_cred`, `<a>_<e>_root` | `agency_a_prd_cred` |
| Groups | `<a>_<e>_admins`, `_engineers`, `_analysts` | `agency_a_prd_analysts` |
| Budget policy | `<a>_<e>_serverless` | |
| ABAC policies | `<a>_<e>_mask_personal_data`, `<a>_<e>_filter_restricted` | |

## 7. Agency resource map

| Group | Resources | Main settings |
|---|---|---|
| Storage | Module `uc_storage`: `aws_s3_bucket`, `_versioning`, `_lifecycle_configuration`, `_server_side_encryption_configuration`, `_public_access_block`, `_ownership_controls` | Versioning `Enabled`. Old versions expire after 30 days. `AES256`, or `aws:kms` with the key and bucket keys. 4 public access settings `true`. `BucketOwnerEnforced`. |
| IAM | `aws_iam_role`, `aws_iam_role_policy`, `time_sleep`, data `databricks_aws_unity_catalog_assume_role_policy`, `databricks_aws_unity_catalog_policy` | Self-assuming trust policy with the credential external ID. The credential uses the role ARN as text, to stop a circular link. |
| UC storage | `databricks_storage_credential`, `databricks_external_location` | URL `s3://<bucket>/`. `ISOLATION_MODE_ISOLATED`. |
| Catalog | `databricks_catalog`, 3 `databricks_schema`, `databricks_volume` | `storage_root = s3://<bucket>/managed`. `ISOLATED`. Volume `EXTERNAL` at `s3://<bucket>/landing`. |
| Identity | `databricks_group` or data `databricks_group`, `databricks_mws_permission_assignment`, `databricks_group_member` | Each group gets `USER` on each workspace. Admins join `tag_steward_group`. |
| Grants | `databricks_grants` on the catalog and `gold` | See section 8. |
| Tags | `databricks_entity_tag_assignment` | `agency`, `env`, `cost_centre` on the catalog. |
| ABAC | 2 `databricks_policy_info` on the catalog | Mask: columns with `personal_data`, for analysts, except admins. Filter: tables with `sensitivity = restricted`, for analysts. |
| Cost | `databricks_budget_policy`, `databricks_access_control_rule_set`, `databricks_budget` (optional) | Tags `agency`, `env`, `cost_centre`. Bound to `workspace_ids`. Engineers and analysts get `roles/budgetPolicy.user`. |
| Isolation | `databricks_workspace_binding` | For the catalog, credential and location, on each workspace. |

## 8. Grants

| Group | Object | Privileges |
|---|---|---|
| Admins | Catalog | `USE_CATALOG`, `USE_SCHEMA`, `CREATE_SCHEMA`, `CREATE_TABLE`, `CREATE_FUNCTION`, `CREATE_VOLUME`, `SELECT`, `MODIFY`, `READ_VOLUME`, `WRITE_VOLUME`, `APPLY_TAG`, `MANAGE` |
| Engineers | Catalog | `USE_CATALOG`, `USE_SCHEMA`, `CREATE_TABLE`, `CREATE_FUNCTION`, `SELECT`, `MODIFY`, `REFRESH`, `READ_VOLUME`, `WRITE_VOLUME` |
| Analysts | Catalog, `gold` | `USE_CATALOG` on the catalog. `USE_SCHEMA`, `SELECT` on `gold`. |

`databricks_grants` is authoritative. It removes grants that people add in the UI.

Agency outputs: `catalog_name`, `schema_names`, `landing_volume_path`, `bucket_name`, `iam_role_arn`, `storage_credential_name`, `external_location_url`, `group_names`, `budget_policy_id`, `abac_policy_names`, `resource_summary`.

## 9. Example: `agency-a.tfvars`

```hcl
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
```

## 10. Folder layout

```
dockyard/
  README.md, LICENSE, NOTICE, CHANGELOG.md
  docs/                     guide.md, setup.md, architecture.md, images/
  spec/dockyard-v1.md
  environment/              *.tf, example.tfvars,
                            modules/vpc, modules/workspace, modules/compute,
                            tests/vpc.tftest.hcl, tests/environment.tftest.hcl
  platform/                 *.tf, example.tfvars, tests/platform.tftest.hcl
  modules/uc_storage/       bucket, IAM role, credential, location, tests/
  modules/agency/           main.tf (catalog), storage.tf, identity.tf, grants.tf,
                            governance.tf, cost.tf, isolation.tf, locals.tf,
                            variables.tf, outputs.tf, versions.tf, tests/
  agency/                   root module, tfvars/agency-a.tfvars, tests/
  scripts/                  create-abac-functions.sh, tests/
  .tflint.hcl
```

## 11. Test plan

All Terraform tests use `terraform test` with `mock_provider` for `aws`, `databricks.mws` (account), `databricks.workspace` and `time`. No account is necessary.

| No. | Test file | Check |
|---|---|---|
| T1 | `environment/tests/vpc.tftest.hcl` | Subnet count and CIDRs for /16 and /20 VPCs. NAT gateway, Elastic IP and default route only when `enable_nat`. Flow logs. Rejects 7 subnets. |
| T2 | `environment/tests/environment.tftest.hcl` | Metastore made only when `create_metastore`, with no `storage_root`, `force_destroy = false` and owner `acme_platform_admins`. Group gets `ADMIN`. Root bucket safety. 4 interface endpoints. No cluster by default. |
| T3 to T5 | `modules/uc_storage/tests/uc_storage.tftest.hcl` | Versioning, lifecycle, encryption (`AES256` or KMS), public access block, ownership. Credential role ARN matches the role. Trust policy uses the credential external ID. Isolation. |
| T3, T6 to T10 | `modules/agency/tests/agency.tftest.hcl` | Names follow section 6. Groups looked up or created. Assignments and bindings for each workspace. Grants follow section 8. Catalog tags. 2 ABAC policies. Budget policy, rule set and alert. |
| T11 | All test files | Bad inputs fail with `expect_failures`: `prefix`, `agency_code` (3 cases), `env`, `aws_account_id`, empty `workspace_ids`, budget without emails, negative budget, bad KMS ARN, `prefix`, region, VPC size, account ID, subnet count, governed tags, catalog name. |
| T12 | `platform/tests/platform.tftest.hcl` | 2 governed tags with their values. One rule set for each tag. Platform catalog open. Metastore grant. Warehouse settings. |
| T13 | `agency/tests/agency_a.tftest.hcl` | The Agency A example, run with `-var-file=tfvars/agency-a.tfvars`. |
| T14 | `scripts/tests/test-create-abac-functions.sh` | 4 statements, warehouse, ownership, stop on the first error, rejects unsafe inputs. A stub CLI takes the place of Databricks. |

Static checks: `terraform fmt -check -recursive`, `terraform validate`, `tflint` with all Terraform rules and the AWS rule set, `checkov`, `shellcheck`. Each skipped checkov check has its reason in the code.

Limits: mocks do not call the APIs. The tests prove the logic and the links between resources. They do not prove that AWS or Databricks accepts the values. Dockyard has not run against a live account. Do a live run in a test account before production use.
