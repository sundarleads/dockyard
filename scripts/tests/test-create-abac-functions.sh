#!/usr/bin/env bash
# Tests for scripts/create-abac-functions.sh. A stub "databricks" command
# takes the place of the real CLI, so no account is necessary.
#
# Usage: scripts/tests/test-create-abac-functions.sh

set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
script="$here/../create-abac-functions.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

passed=0
failed=0

pass() { echo "PASS: $1"; passed=$((passed + 1)); }
fail() { echo "FAIL: $1"; failed=$((failed + 1)); }

# Stub CLI. It writes each payload to calls.log and returns the state in
# STUB_STATE (default SUCCEEDED).
mkdir -p "$work/bin"
cat > "$work/bin/databricks" <<'STUB'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do
  if [ "$1" = "--json" ]; then
    printf '%s\n' "$2" >> "$STUB_LOG"
  fi
  shift
done
printf '{"statement_id":"x","status":{"state":"%s"}}\n' "${STUB_STATE:-SUCCEEDED}"
STUB
chmod +x "$work/bin/databricks"

export PATH="$work/bin:$PATH"
export STUB_LOG="$work/calls.log"
export DATABRICKS_HOST="https://dbc-00000000-0000.cloud.databricks.com"

good_args=(acme_platform 0123456789abcdef acme_platform_admins)

# 1. Success: 4 statements in the platform catalog.
: > "$STUB_LOG"
if "$script" "${good_args[@]}" > "$work/out.txt" 2>&1; then
  pass "script succeeds with valid inputs"
else
  fail "script succeeds with valid inputs"
fi

count="$(wc -l < "$STUB_LOG" | tr -d ' ')"
if [ "$count" = "4" ]; then pass "script runs 4 statements"; else fail "script runs 4 statements (got $count)"; fi

if grep -q 'acme_platform.governance.mask_personal_data' "$STUB_LOG" && grep -q 'acme_platform.governance.filter_restricted' "$STUB_LOG"; then
  pass "script creates both functions in the platform catalog"
else
  fail "script creates both functions in the platform catalog"
fi

if grep -q '"warehouse_id": "0123456789abcdef"' "$STUB_LOG"; then
  pass "script uses the given warehouse"
else
  fail "script uses the given warehouse"
fi

tick=$'\x60'
if grep -qF "OWNER TO ${tick}acme_platform_admins${tick}" "$STUB_LOG"; then
  pass "script gives ownership to the admin group"
else
  fail "script gives ownership to the admin group"
fi

# 2. A failed statement stops the script with exit code 1.
: > "$STUB_LOG"
set +e
STUB_STATE=FAILED "$script" "${good_args[@]}" > "$work/out.txt" 2>&1
rc=$?
set -e
count="$(wc -l < "$STUB_LOG" | tr -d ' ')"
if [ "$rc" = "1" ] && [ "$count" = "1" ]; then
  pass "script stops at the first failed statement"
else
  fail "script stops at the first failed statement (exit $rc, $count calls)"
fi

# 3. Bad inputs stop the script with exit code 2, before any call.
check_rejects() {
  local name="$1"
  shift
  : > "$STUB_LOG"
  set +e
  "$script" "$@" > "$work/out.txt" 2>&1
  local code=$?
  set -e
  if [ "$code" = "2" ] && [ ! -s "$STUB_LOG" ]; then
    pass "script rejects $name"
  else
    fail "script rejects $name (exit $code)"
  fi
}

check_rejects "a catalog name with SQL" 'acme_platform; DROP CATALOG x' 0123456789abcdef acme_platform_admins
check_rejects "a bad warehouse ID" acme_platform not-a-warehouse acme_platform_admins
check_rejects "a group name with a backtick" acme_platform 0123456789abcdef 'admins`; DROP'
check_rejects "missing arguments" acme_platform

echo
echo "$passed passed, $failed failed"
[ "$failed" = "0" ]
