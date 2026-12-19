#!/usr/bin/env bash
# Second pass for the Docker/tool stages once the proxy CA and missing tools were in place.
set -u
cd "$(dirname "$0")/../.."; source /tmp/qaenv.sh
export PAO_EXTRA_CA_FILE="$PWD/test-results/raw/proxy-ca.pem"
L=test-results/evidence/logs
run() { local n=$1; shift; local t0=$SECONDS; "$@" >"$L/$n.log" 2>&1; local rc=$?
  echo "--- $n EXIT $rc $((SECONDS-t0))s" >>test-results/raw/stages.txt; echo "$n $rc"; }
run ops-check ./pao ops check
run gen-check test-results/scripts/gen_check_jar.sh
run security ./pao security
run e2e ./pao test e2e
run perf ./pao perf e2e
