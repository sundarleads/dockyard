# Dockyard: set-up

This document gives the deploy steps and the test steps. Do the four parts in this order: environment, platform, ABAC functions, agency.

Dockyard has not run against a live AWS or Databricks account. Do a first run in a test account before production use.

## 1. Before you start

Make sure that you have these items:

- Terraform 1.11 or later.
- The Databricks CLI and Python 3.
- One Databricks account service principal. It must be account admin and tag policy creator (`roles/tagPolicy.creator`).
- AWS rights to create VPC, IAM, S3 and CloudWatch Logs resources.
- An S3 bucket for the Terraform state.

Check the PrivateLink service names for your region in `environment/locals.tf`. Compare them with the Databricks docs (PrivateLink VPC endpoint services).

## 2. Set the credentials

No file holds a secret. Set these values in your shell before each command:

```bash
export AWS_PROFILE=<your-aws-profile>
export DATABRICKS_CLIENT_ID=<service-principal-client-id>
export DATABRICKS_CLIENT_SECRET=<service-principal-secret>
```

Do not put these values in a tfvars file.

## 3. Build the environment

Run this part one time for each platform.

1. Copy `environment/example.tfvars` to `environment/terraform.tfvars`.
2. Set your values: `prefix`, `env`, `app_id`, `aws_region`, `databricks_account_id`, `deployer_application_id`, `admin_user_email`, `admin_display_name`.
3. Set `create_metastore = true` only for the first platform in the region.
4. Run these commands:

```bash
cd environment
terraform init \
  -backend-config="bucket=<state-bucket>" \
  -backend-config="region=<state-region>" \
  -backend-config="key=dockyard/environment/<app>/<env>/<region>/terraform.tfstate"
terraform plan -out=tfplan
terraform apply tfplan
terraform output
```

5. Keep the outputs `workspace_url`, `workspace_id`, `metastore_id` and `aws_account_id`. The next parts use them.

## 4. Build the platform

Run this part one time for each region.

1. Edit `platform/example.tfvars`. Set `workspace_url` and `metastore_id` from the environment outputs.
2. Set `create_governed_tags = false` when the governed tags exist in the account already. Governed tags are account-wide.
3. Run these commands:

```bash
cd ../platform
terraform init \
  -backend-config="bucket=<state-bucket>" \
  -backend-config="region=<state-region>" \
  -backend-config="key=dockyard/platform/<region>/terraform.tfstate"
terraform apply -var-file=example.tfvars
```

## 5. Create the ABAC functions

Terraform has no resource for SQL functions. The script creates them with the Databricks CLI. Run it from the `platform/` folder:

```bash
export DATABRICKS_HOST=<workspace_url>
../scripts/create-abac-functions.sh \
  "$(terraform output -raw platform_catalog)" \
  "$(terraform output -raw sql_warehouse_id)" \
  acme_platform_admins
```

Use the name of your platform admins group in place of `acme_platform_admins`. The script replaces the functions each time, so you can run it again. If the SQL warehouse was starting, the first statement can fail. Then run the script again.

## 6. Onboard an agency

Run this part one time for each agency.

1. Copy the example file:

```bash
cd ../agency
cp tfvars/agency-a.tfvars tfvars/agency-b.tfvars
```

2. Edit the new file. Set `agency_code`, `agency_name`, `env`, `cost_centre`, `aws_account_id`, `aws_region`, `databricks_account_id`, `workspace_url` and `workspace_ids`.
3. Set `create_groups = true` if your identity provider does not sync the agency groups.
4. Set `monthly_budget_usd` and `budget_alert_emails` for a budget alert. Set `monthly_budget_usd = null` for no alert.
5. Run these commands. Use one state key for each agency:

```bash
terraform init -reconfigure \
  -backend-config="bucket=<state-bucket>" \
  -backend-config="region=<state-region>" \
  -backend-config="key=dockyard/agency/agency_b/prd/terraform.tfstate"
terraform apply -var-file=tfvars/agency-b.tfvars
terraform output resource_summary
```

Use `-reconfigure` when you change to a different agency.

## 7. Protect a column or a table

1. As an agency admin, put the governed tag `personal_data` on a `STRING` column. Analysts then see `****` in that column.
2. Put the governed tag `sensitivity = restricted` on a table. Analysts then see no rows of that table.

The Databricks docs say that tag changes can take a few minutes to take effect.

## 8. Run the tests

The tests use mock providers. They need no AWS or Databricks account.

```bash
for part in environment platform modules/uc_storage modules/agency; do
  terraform -chdir="$part" init -backend=false
  terraform -chdir="$part" test
done
terraform -chdir=agency init -backend=false
terraform -chdir=agency test -var-file=tfvars/agency-a.tfvars
scripts/tests/test-create-abac-functions.sh
```

| Test file | Checks |
|---|---|
| `environment/tests/vpc.tftest.hcl` | Subnet layout, NAT gateway and Elastic IP switch, flow logs, subnet count limits. |
| `environment/tests/environment.tftest.hcl` | Metastore choice, admins group, root bucket safety, PrivateLink endpoints, input checks. |
| `modules/uc_storage/tests/uc_storage.tftest.hcl` | Bucket safety, encryption with and without KMS, lifecycle, trust policy, isolation. |
| `platform/tests/platform.tftest.hcl` | Governed tags, rule sets, platform catalog, grants, warehouse, input checks. |
| `modules/agency/tests/agency.tftest.hcl` | Names, catalog, groups, grants, tags, ABAC policies, budget, bindings, 10 input checks. |
| `agency/tests/agency_a.tftest.hcl` | The Agency A example from its tfvars file. |
| `scripts/tests/test-create-abac-functions.sh` | SQL statements, warehouse, ownership, stop on error, unsafe inputs. A stub CLI takes the place of Databricks. |

Run these static checks too:

```bash
terraform fmt -check -recursive
tflint --init --config "$(git rev-parse --show-toplevel)/.tflint.hcl"
tflint --recursive --config "$(git rev-parse --show-toplevel)/.tflint.hcl"
checkov -d .
shellcheck scripts/*.sh scripts/tests/*.sh
```

Run `terraform validate` in each part folder after `terraform init -backend=false`.

The tests show that the Terraform logic is correct. They do not show that AWS or Databricks accept the values, because mock providers do not call the APIs.

## 9. Remove an agency

Run `terraform destroy -var-file=tfvars/<agency>.tfvars` with the state key of that agency. By default (`force_destroy_bucket = false`), `terraform destroy` cannot delete the agency bucket when it holds objects. Keep this value `false` for production.
