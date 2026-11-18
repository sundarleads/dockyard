# Dockyard: how it works

This document tells how Dockyard builds the platform and onboards each agency. An agency can be any tenant on the platform, for example a business unit or a department. The spec (`spec/dockyard-v1.md`) tells what to build. This document tells how the parts work together.

The examples use the prefix `acme`, the region `ap-southeast-1`, and two agencies: Agency A and Agency B. All names start with the prefix. Set your own prefix in each tfvars file.

The diagrams are in `docs/images/`: `01-overview.png` (architecture), `02-account-console.png` (account level) and `03-unity-catalog.png` (each agency). The text below matches them.

![Dockyard architecture](images/01-overview.png)

## 1. The idea

A shared Databricks platform serves many agencies. Each agency needs the same set-up: storage, a catalog, groups, grants, governed tags, access rules and cost controls. When people do this set-up by hand, the work is slow and each agency is a little different.

Dockyard does it in two stages:

1. **Build the yard one time.** The environment and platform parts make a secure platform in your AWS account.
2. **Dock each agency.** One tfvars file and one `terraform apply` give an agency its own governed area on the platform.

## 2. Build order

| Step | Folder | Runs | Result |
|---|---|---|---|
| 1 | `environment/` | One time for each platform | Network, PrivateLink, workspace, metastore link, platform admins group. |
| 2 | `platform/` | One time for each region | Governed tags, tag stewards group, platform catalog, SQL warehouse. |
| 3 | `scripts/create-abac-functions.sh` | After step 2 | The two ABAC functions in the platform catalog. |
| 4 | `agency/` | One time for each agency | Storage, catalog, groups, grants, tags, ABAC policies, budget policy, isolation. |

Each step has its own Terraform state. Each agency has its own state file, so a change for one agency cannot change another agency.

## 3. What Dockyard creates in AWS

### 3.1 Network (environment part)

| Object | Example | Purpose |
|---|---|---|
| VPC | `10.20.0.0/16` | One private network for the workspace. |
| Private subnets | `10.20.0.0/19` (AZ a), `10.20.32.0/19` (AZ b) | The classic compute nodes. No public IP addresses. Databricks needs at least two availability zones. |
| Endpoint subnets | `10.20.224.0/24` (AZ a), `10.20.225.0/24` (AZ b) | The interface VPC endpoints. Their route table has the local route only. |
| Public subnet | `10.20.240.0/24` | The NAT gateway only. |
| Internet gateway | `acme-prd-igw` | Internet access for the public subnet. |
| NAT gateway and Elastic IP | `acme-prd-nat` | Outbound internet for the compute nodes, for example to install libraries. Sources that allow access by IP address see this one Elastic IP. |
| Interface endpoints | Databricks REST API, SCC relay, STS, Kinesis | Private paths from the compute nodes to Databricks and to AWS services. |
| S3 gateway endpoint | On the private route table | S3 traffic stays inside AWS. |
| Workspace security group | `acme-prd-workspace-sg` | Traffic between nodes, and outbound ports 443, 2443, 5432, 6666, 8443 to 8451. |
| Endpoint security group | `acme-prd-endpoint-sg` | Accepts traffic from the workspace security group only. |
| Default security group | `acme-prd-default-sg-unused` | All rules removed, so that nothing uses it. |
| VPC flow logs | `/dockyard/acme-prd/vpc-flow-logs` | All traffic, kept 365 days in CloudWatch Logs. |

The VPC is cut into 8 equal blocks. Blocks 0 to 5 are for private subnets (2 to 6 subnets). Block 7 holds the small endpoint subnets and the public subnet. The VPC can be from `/16` to `/20`.

### 3.2 IAM and storage

| Object | Part | Purpose |
|---|---|---|
| Cross-account IAM role `acme-prd-databricks-cross-account` | Environment | Databricks uses it to start and stop the compute nodes in your account. |
| Workspace root bucket `acme-prd-databricks-root-<aws_account_id>` | Environment | Workspace system data. |
| Platform bucket `acme-platform-ap-southeast-1-<aws_account_id>` | Platform | Managed storage of the platform catalog. |
| One IAM role for the platform bucket | Platform | Unity Catalog uses it to read and write the platform bucket. |
| Agency bucket `acme-agency-a-prd-<aws_account_id>` | Agency | Managed tables (folder `managed/`) and landing files (folder `landing/`) of one agency. |
| One IAM role for each agency bucket, `acme-agency-a-prd-uc` | Agency | Unity Catalog uses it to read and write that bucket only. |

All buckets have these settings:

- Encryption: SSE-S3 (AES256), or SSE-KMS when you give a KMS key.
- Versioning on. Old versions expire after 30 days. Incomplete uploads are removed after 7 days.
- All four public access settings on.
- Object ownership `BucketOwnerEnforced` (no ACLs).

Each Unity Catalog IAM role trusts the Unity Catalog master role and itself (self-assuming), with the external ID of its storage credential. The provider data sources write these policies, so they follow the current Databricks rules.

## 4. What Dockyard creates in Databricks

### 4.1 Account level

![Account level](images/02-account-console.png)

| Object | Part | Purpose |
|---|---|---|
| Workspace `acme-prd-workspace` | Environment | The workspace for all agencies. |
| Network configuration, VPC endpoint registrations, private access settings | Environment | Back-end PrivateLink. The front-end stays public in this version. |
| Credential and storage configurations | Environment | Link the cross-account role and the root bucket to the workspace. |
| Metastore assignment | Environment | Links the workspace to the region metastore. Dockyard can create the metastore (first platform in a region), with no root storage. |
| Group `acme_platform_admins` | Environment | Workspace admin. Owner of all Unity Catalog objects. The first admin and the Terraform service principal are members. |
| Service principal `acme-prd-sp` | Environment | For jobs and CI inside the workspace. Workspace user only. |
| Governed tags `sensitivity` and `personal_data` | Platform | Account-wide tags with fixed values. The ABAC policies use them. |
| Group `acme_tag_stewards` | Platform | Can assign the governed tags. Each agency admins group joins it. |
| One serverless budget policy for each agency | Agency | Puts the agency cost tags on serverless usage. |

Governed tag values:

| Tag | Values |
|---|---|
| `sensitivity` | `public`, `internal`, `restricted` |
| `personal_data` | `nric`, `name`, `contact`, `address`, `other` |

### 4.2 Workspace and Unity Catalog (platform part)

| Object | Purpose |
|---|---|
| Metastore grant to `acme_platform_admins` | `CREATE_CATALOG`, `CREATE_EXTERNAL_LOCATION`, `CREATE_STORAGE_CREDENTIAL`. Other grants on the shared metastore do not change. |
| Catalog `acme_platform` with schema `governance` | Holds the shared ABAC functions. Open to all workspaces. All account users can use the functions. |
| Function `acme_platform.governance.mask_personal_data(value STRING)` | Returns `****` in place of the value. |
| Function `acme_platform.governance.filter_restricted()` | Returns false, so the table shows no rows. |
| Serverless SQL warehouse `acme-platform-sql` | 2X-Small. Stops after 10 minutes. The function script and the platform admins use it. |

## 5. What each agency gets

![Each agency in Unity Catalog](images/03-unity-catalog.png)

One tfvars file gives the agency all of these objects. Example for Agency A:

| Object | Name |
|---|---|
| Catalog | `agency_a_prd` |
| Schemas | `bronze`, `silver`, `gold` |
| Landing volume | `/Volumes/agency_a_prd/bronze/landing` (external, in the `landing/` folder of the agency bucket) |
| Storage credential and external location | `agency_a_prd_cred`, `agency_a_prd_root` |
| Groups | `agency_a_prd_admins`, `agency_a_prd_engineers`, `agency_a_prd_analysts` |
| Catalog tags | `agency = agency_a`, `env = prd`, `cost_centre = cc-1001` |
| ABAC policies | `agency_a_prd_mask_personal_data`, `agency_a_prd_filter_restricted` |
| Budget policy | `agency_a_prd_serverless`, with an optional monthly budget alert by email |
| Workspace bindings | Catalog, credential and location usable only from the agency workspaces |

### 5.1 Access

| Group | Catalog | Schemas | ABAC |
|---|---|---|---|
| `_admins` | All privileges, including `MANAGE` and `APPLY_TAG` | All | Not affected. Can assign governed tags. |
| `_engineers` | `USE_CATALOG` and read and write privileges | All, and the landing volume | Not affected. |
| `_analysts` | `USE_CATALOG` | `gold` only (`USE_SCHEMA`, `SELECT`) | Columns with `personal_data` show `****`. Tables with `sensitivity = restricted` show no rows. |

How an agency protects a column: an agency admin puts the governed tag `personal_data` on the column. The mask policy then applies to analysts. The Databricks docs say that tag changes can take a few minutes to take effect. Nobody writes a view or a function for each table.

### 5.2 Ownership and drift

- `acme_platform_admins` owns every catalog, schema, volume, credential and location. No object depends on one person.
- The grants are authoritative. When a person adds a grant in the UI, the next `terraform apply` removes it. Change access in the tfvars file or the module.

### 5.3 Groups

- Default (`create_groups = false`): Dockyard looks up the three groups. Use this when your identity provider syncs the groups.
- `create_groups = true`: Dockyard creates the three groups.
- In both cases, Dockyard assigns each group to each agency workspace as a workspace user.

## 6. How traffic moves

| From | To | Route |
|---|---|---|
| Agency users | Workspace web app | Internet. The front-end is public in this version. |
| Classic compute nodes | Databricks REST API | Interface endpoint, PrivateLink. |
| Classic compute nodes | Secure cluster connectivity relay | Interface endpoint, PrivateLink. |
| Classic compute nodes | S3 buckets | S3 gateway endpoint, inside AWS. |
| Classic compute nodes | STS and Kinesis | Interface endpoints. |
| Classic compute nodes | Internet (libraries, outside sources) | NAT gateway with one Elastic IP. |
| Serverless compute | Agency buckets | Runs in Databricks. Reads and writes through the agency storage credential. |
| Unity Catalog | Each bucket | Through the storage credential and the IAM role of that bucket. |

## 7. Cost visibility

- Each agency budget policy puts `agency`, `env` and `cost_centre` on all serverless usage of the agency users.
- The tags appear in the `custom_tags` column of `system.billing.usage`. Cost reports can group the usage by these tags.
- Budget policies do not tag classic compute.

## 8. Customise for each client

Dockyard is not only for government agencies. An "agency" can be any tenant on a shared platform: a business unit, a department, a subsidiary or a project team. Each client changes the inputs to fit its needs. The tests check the rules for each input.

| What the client changes | Where | Example |
|---|---|---|
| Names of all objects | `prefix` in each tfvars file | `acme`, or the client's short code |
| Region and AWS account | `aws_region`, `aws_account_id` | `ap-southeast-1` |
| Network size and zones | `vpc_cidr` (/16 to /20), `private_subnet_count` (2 to 6) | `10.30.0.0/20`, 3 zones |
| Internet access | `enable_nat` | `false` for a fully private design that the client has tested |
| Audit logs | `enable_flow_logs`, `flow_logs_retention_days` | 365 days, or a longer period for audit rules |
| Encryption | `kms_key_arn` for each agency bucket | A client key in AWS KMS |
| Metastore | `create_metastore` | Create one, or use the metastore that exists |
| Governed tags and their values | `governed_tags` in the platform part | Add a tag such as `data_domain` |
| Groups | `create_groups` | Create the groups, or use the groups from the identity provider |
| Workspaces of each agency | `workspace_ids` | One workspace, or several |
| Cost control | `cost_centre`, `monthly_budget_usd`, `budget_alert_emails` | A monthly alert at 1,500 USD (about SGD 2,000). Databricks budgets are in USD. |
| Data retention in S3 (root bucket) | `noncurrent_version_days` in the environment part | 30 days |

Some rules are in the module code, not in a tfvars file. A client can change them in one place:

| Rule | File |
|---|---|
| Privileges of each group | `modules/agency/grants.tf` (`catalog_privileges`) |
| Schema names | `modules/agency/locals.tf` (`schemas`) |
| What the mask and the row filter do | `scripts/create-abac-functions.sh` |
| Which columns and tables the ABAC policies apply to | `modules/agency/governance.tf` |

## 9. Not in this version

- Front-end PrivateLink (private access to the web app).
- A second NAT gateway in the second availability zone.
- Customer-managed keys for the workspace root storage.

Dockyard has not run against a live AWS or Databricks account. The tests use mock providers. They check the logic, not the APIs.

Before the first run, check the PrivateLink service names for your region in `environment/locals.tf` against the Databricks docs.
