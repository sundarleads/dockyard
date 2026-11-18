# Dockyard

Terraform that builds a secure Databricks platform on AWS and gives each agency one governed catalog.

A shared Databricks platform serves many agencies. Each agency needs the same set-up: storage, a catalog, groups, grants, governed tags, access rules and cost controls. Dockyard builds the platform one time. Then it onboards each agency with one tfvars file and one `terraform apply`.

An "agency" can be any tenant on a shared platform: a government agency, a business unit, a department or a project team.

![Dockyard architecture](docs/images/01-overview.png)

## What it does

| Part | Runs | Creates |
|---|---|---|
| `environment/` | One time for each platform | VPC with private subnets, NAT gateway and Elastic IP, VPC flow logs, back-end PrivateLink (REST API and secure cluster connectivity), STS and Kinesis endpoints, cross-account role, root bucket, workspace, metastore assignment, platform admins group. |
| `platform/` | One time for each region | Governed tags `sensitivity` and `personal_data`, tag stewards group, platform catalog with the `governance` schema, small serverless SQL warehouse. |
| `scripts/create-abac-functions.sh` | After `platform/` | The two ABAC functions: `mask_personal_data` and `filter_restricted`. |
| `agency/` | One time for each agency | S3 bucket, IAM role, storage credential, external location, catalog with `bronze`, `silver`, `gold`, landing volume, 3 groups, grants, catalog tags, 2 ABAC policies, serverless budget policy, budget alert, workspace bindings. |

All names start with the `prefix` input. The examples use `acme`, a placeholder name.

Access for each agency:

| Group | Access |
|---|---|
| Agency admins | All privileges on the catalog, including `MANAGE` and `APPLY_TAG`. Not affected by the ABAC policies. |
| Agency engineers | Read and write on all schemas and the landing volume. |
| Agency analysts | Read on `gold` only. Columns with the governed tag `personal_data` show `****`. Tables with `sensitivity = restricted` show no rows. |

## What you need

- Terraform 1.11 or later. Databricks provider 1.139. AWS provider 6.70. Time provider 0.13.
- One Databricks account service principal with these rights:
  - Account admin (groups, workspace assignment, budget policies, rule sets).
  - Metastore admin, or ownership through the platform admins group.
  - Tag policy creator (`roles/tagPolicy.creator`) for the platform part.
- AWS rights to create VPC, IAM, S3 and CloudWatch Logs resources.
- An S3 bucket for the Terraform state.
- The Databricks CLI and Python 3 for the ABAC function script.
- Serverless compute, or Databricks Runtime 16.4 or later, to read tables with ABAC policies.

## Quick start

1. Set `AWS_PROFILE`, `DATABRICKS_CLIENT_ID` and `DATABRICKS_CLIENT_SECRET` in your shell.
2. Apply `environment/` with your copy of `environment/example.tfvars`.
3. Apply `platform/` with the outputs of the environment part.
4. Run `scripts/create-abac-functions.sh` to create the ABAC functions.
5. Copy `agency/tfvars/agency-a.tfvars`, edit it, and apply `agency/` for each agency.

The full commands are in [docs/setup.md](docs/setup.md).

Dockyard has not run against a live AWS or Databricks account. The tests use mock providers. Do a live run in a test account before production use.

## Folder map

| Path | Content |
|---|---|
| `environment/` | Root module for the network, PrivateLink, workspace and metastore assignment. Local modules `vpc`, `workspace`, `compute`. |
| `platform/` | Root module for the governed tags, tag stewards group, platform catalog and SQL warehouse. |
| `agency/` | Root module that onboards one agency. `tfvars/` holds one file for each agency. |
| `modules/agency/` | The agency module: storage, catalog, groups, grants, tags, ABAC policies, cost and isolation. |
| `modules/uc_storage/` | One S3 bucket with its IAM role, storage credential and external location. |
| `scripts/` | `create-abac-functions.sh` and its test. |
| `docs/` | Guide, set-up steps, architecture and diagrams. |
| `spec/` | Design spec for version 1. |
| `.tflint.hcl` | TFLint settings. |
| `LICENSE`, `NOTICE`, `CHANGELOG.md` | Licence, third-party parts and versions. |

## Docs

- [docs/guide.md](docs/guide.md): what Dockyard does, how it works, security and limits.
- [docs/setup.md](docs/setup.md): deploy steps and tests.
- [docs/architecture.md](docs/architecture.md): AWS side, Databricks side, each agency and the traffic paths.
- [spec/dockyard-v1.md](spec/dockyard-v1.md): design spec for version 1.

## Licence

Copyright (c) 2026 Yougasundar Panneer Selvam. All rights reserved. No use without written permission. See LICENSE and NOTICE.
