#!/usr/bin/env bash
# Create the shared ABAC functions of Dockyard in the platform catalog.
#
# Terraform has no resource for SQL functions, so this script creates them
# with the Databricks CLI (SQL Statement Execution API). Run it after
# "terraform apply" in platform/, and before the first agency.
#
# Usage:
#   scripts/create-abac-functions.sh <platform_catalog> <sql_warehouse_id> <platform_admin_group>
#
# Authentication comes from the environment:
#   DATABRICKS_HOST (workspace URL), DATABRICKS_CLIENT_ID, DATABRICKS_CLIENT_SECRET
#
# The script is safe to run again. It replaces the functions each time.

set -euo pipefail

usage() {
  echo "Usage: $0 <platform_catalog> <sql_warehouse_id> <platform_admin_group>" >&2
}

if [ "$#" -ne 3 ]; then
  usage
  exit 2
fi

catalog="$1"
warehouse_id="$2"
admin_group="$3"

# Check the inputs, so that no input can change the SQL statements.
if [[ ! "$catalog" =~ ^[a-z][a-z0-9_]{1,40}$ ]]; then
  echo "Error: the platform catalog name is not valid: $catalog" >&2
  exit 2
fi

if [[ ! "$warehouse_id" =~ ^[0-9a-f]{16}$ ]]; then
  echo "Error: the SQL warehouse ID is not valid: $warehouse_id" >&2
  exit 2
fi

if [[ ! "$admin_group" =~ ^[A-Za-z0-9_.\ -]{1,100}$ ]]; then
  echo "Error: the admin group name is not valid: $admin_group" >&2
  exit 2
fi

for tool in databricks python3; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Error: $tool is not installed." >&2
    exit 1
  fi
done

if [ -z "${DATABRICKS_HOST:-}" ]; then
  echo "Error: set DATABRICKS_HOST to the workspace URL." >&2
  exit 1
fi

schema="${catalog}.governance"

# Run one SQL statement and stop when it does not succeed.
run_sql() {
  local statement="$1"
  local payload response state

  payload="$(python3 -c 'import json, sys; print(json.dumps({"warehouse_id": sys.argv[1], "statement": sys.argv[2], "wait_timeout": "50s", "on_wait_timeout": "CANCEL"}))' "$warehouse_id" "$statement")"
  response="$(databricks api post /api/2.0/sql/statements --json "$payload")"
  state="$(printf '%s' "$response" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("status", {}).get("state", "UNKNOWN"))')"

  if [ "$state" != "SUCCEEDED" ]; then
    echo "Error: the statement did not succeed (state: $state)." >&2
    printf '%s\n' "$response" >&2
    echo "If the warehouse was starting, run the script again." >&2
    exit 1
  fi
}

echo "Creating ${schema}.mask_personal_data"
run_sql "CREATE OR REPLACE FUNCTION ${schema}.mask_personal_data(value STRING)
RETURNS STRING
COMMENT 'Dockyard ABAC column mask. Hides the value of a column with the governed tag personal_data.'
RETURN CASE WHEN value IS NULL THEN NULL ELSE '****' END"

echo "Creating ${schema}.filter_restricted"
run_sql "CREATE OR REPLACE FUNCTION ${schema}.filter_restricted()
RETURNS BOOLEAN
COMMENT 'Dockyard ABAC row filter. Hides all rows of a table with sensitivity = restricted from the groups in the policy.'
RETURN FALSE"

echo "Giving ownership to ${admin_group}"
run_sql "ALTER FUNCTION ${schema}.mask_personal_data OWNER TO \`${admin_group}\`"
run_sql "ALTER FUNCTION ${schema}.filter_restricted OWNER TO \`${admin_group}\`"

echo "Done. The ABAC functions are in ${schema}."
