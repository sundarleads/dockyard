# Dockyard: guide

## Purpose

Dockyard builds a secure Databricks platform on AWS one time. Then it onboards each agency onto the platform with one tfvars file and one `terraform apply`.

When people set up each agency by hand, the work is slow and each agency is a little different. Dockyard gives each agency the same governed area: storage, a catalog, groups, grants, governed tags, access rules and cost controls.

## Who uses it

| Role | Task |
|---|---|
| Platform engineer | Applies the environment and platform parts. Runs the ABAC function script. |
| Platform admin | Writes one tfvars file for each new agency and applies the agency part. |
| Agency admin | Puts governed tags on columns and tables. Manages the agency catalog. |
| Agency engineer | Loads data into the landing volume and the `bronze`, `silver` and `gold` schemas. |
| Agency analyst | Reads the `gold` schema. Sees masked personal data. |

An "agency" can be any tenant on a shared platform: a government agency, a business unit, a department or a project team.

## How it works

1. **Environment.** Terraform makes the VPC, subnets, NAT gateway, flow logs and VPC endpoints. It registers back-end PrivateLink with Databricks. It makes the cross-account role, the root bucket and the workspace. It assigns the region metastore and makes the platform admins group.
2. **Platform.** Terraform makes the governed tags `sensitivity` and `personal_data` and the tag stewards group. It makes the platform catalog with the `governance` schema and a small serverless SQL warehouse.
3. **ABAC functions.** `scripts/create-abac-functions.sh` creates `mask_personal_data` and `filter_restricted` in the `governance` schema. It gives their ownership to the platform admins group.
4. **Agency.** One tfvars file and one `terraform apply` give the agency its storage: a bucket, an IAM role, a storage credential and an external location. They also give its catalog, schemas, landing volume, groups and grants. Last, they add the tags, ABAC policies, budget policy and workspace bindings.
5. **Protect data.** An agency admin puts the governed tag `personal_data` on a column. The mask policy then applies to analysts. Nobody writes a view or a function for each table.

Each part has its own Terraform state. Each agency has its own state file, so a change for one agency cannot change another agency.

## What it creates

| Part | AWS | Databricks |
|---|---|---|
| Environment | VPC, private and endpoint subnets, public NAT subnet, internet gateway, NAT gateway, Elastic IP, S3 gateway endpoint, interface endpoints (REST API, SCC relay, STS, Kinesis), security groups, flow logs, cross-account role, root bucket | Workspace, network configuration, VPC endpoint registrations, private access settings, credential and storage configurations, metastore assignment (optional metastore), platform admins group, app service principal, optional single-node cluster |
| Platform | Platform bucket and its IAM role | Metastore grant, governed tags, rule sets, tag stewards group, platform catalog, `governance` schema, serverless SQL warehouse |
| ABAC script | None | Functions `mask_personal_data(value STRING)` and `filter_restricted()` |
| Agency | Agency bucket (`managed/` and `landing/` folders) and its IAM role | Storage credential, external location, catalog, 3 schemas, landing volume, 3 groups, grants, catalog tags, 2 ABAC policies, budget policy, optional budget alert, workspace bindings |

Example names for Agency A (`agency/tfvars/agency-a.tfvars`):

| Object | Name |
|---|---|
| Catalog | `agency_a_prd` |
| Schemas | `agency_a_prd.bronze`, `.silver`, `.gold` |
| Landing volume | `/Volumes/agency_a_prd/bronze/landing` |
| S3 bucket | `acme-agency-a-prd-<aws_account_id>` |
| Groups | `agency_a_prd_admins`, `agency_a_prd_engineers`, `agency_a_prd_analysts` |
| ABAC policies | `agency_a_prd_mask_personal_data`, `agency_a_prd_filter_restricted` |
| Budget policy | `agency_a_prd_serverless` |

The output `resource_summary` of the agency part lists the objects of one agency.

## Databricks features it uses

- Customer-managed VPC with back-end PrivateLink and secure cluster connectivity.
- Unity Catalog: metastore, catalogs, schemas, external volume, storage credentials, external locations.
- Workspace bindings (catalog, credential and location bound to the agency workspaces).
- Governed tags (tag policies) and account rule sets for tag assigners.
- Attribute-based access control (ABAC): one column mask policy and one row filter policy for each agency.
- Serverless budget policies and budget alerts. Cost tags appear in `system.billing.usage`.
- Serverless SQL warehouse and the SQL Statement Execution API (for the function script).
- Databricks Terraform provider data sources for the IAM and bucket policies.

## Security

- No file holds a secret. Credentials come from the shell environment only.
- The compute nodes have no public IP addresses. Outbound traffic goes through one NAT gateway.
- The endpoint security group accepts traffic from the workspace security group only.
- The default security group has no rules.
- VPC flow logs record all traffic. The default retention is 365 days.
- All buckets: SSE-S3, or SSE-KMS with a key for agency buckets. Versioning on. All four public access settings on. Object ownership `BucketOwnerEnforced`.
- Each agency bucket has its own IAM role. Unity Catalog uses that role for that bucket only.
- The agency catalog, credential and location are isolated. Only the agency workspaces can use them.
- The platform admins group owns all Unity Catalog objects. No object is owned by a person.
- `databricks_grants` and the rule sets are authoritative. The next `terraform apply` removes grants that people add in the UI.
- Analysts see `****` in columns with the governed tag `personal_data`. They see no rows of tables with `sensitivity = restricted`.

Security scan exceptions. Each exception has its reason in the code, next to the resource:

| Check | Resource | Reason |
|---|---|---|
| CKV_AWS_18 | S3 buckets | Use CloudTrail S3 data events and Unity Catalog audit logs for access audit. |
| CKV_AWS_144 | S3 buckets | Cross-region replication is a disaster recovery choice with its own cost. |
| CKV2_AWS_62 | S3 buckets | Databricks managed file events set up notifications when necessary. |
| CKV_AWS_145 | Root bucket | The root bucket uses SSE-S3. Customer-managed keys for workspace storage are a separate Databricks set-up. |
| CKV_AWS_158 | Flow log group | KMS for the log group is optional. The default uses CloudWatch Logs encryption. |
| CKV_AWS_394 | Availability zones | The module uses the first zones in name order. A new zone does not change the subnets. |
| CKV2_AWS_5 | Workspace security group | Databricks attaches it to the cluster instances. |

## Limits

- Dockyard has not run against a live AWS or Databricks account. The tests use mock providers. They check the logic, not the APIs.
- Terraform has no resource for SQL functions. A script creates the ABAC functions.
- Budget policies tag serverless compute only. They do not tag classic clusters.
- Put `personal_data` only on `STRING` columns. The mask function takes and returns `STRING`.
- Governed tags are account-wide. In a second region, set `create_governed_tags = false`.
- The front-end of the workspace is public. Front-end PrivateLink is not in this version.
- There is one NAT gateway, in the first availability zone.
- The root bucket uses SSE-S3. Customer-managed keys for workspace storage are not in this version.
- The environment part does not pass a KMS key to the flow log group. The `vpc` module has the input `flow_logs_kms_key_arn`.
- Check the PrivateLink service names in `environment/locals.tf` against the Databricks docs for your region before the first run.

For the full design, read [architecture.md](architecture.md) and [../spec/dockyard-v1.md](../spec/dockyard-v1.md).
