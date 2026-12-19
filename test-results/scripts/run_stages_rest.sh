#!/usr/bin/env bash
# Runs the ci stages that need Docker or extra tools, one log each; results go to raw/stages.txt.
set -u
cd "$(dirname "$0")/../.."
source /tmp/qaenv.sh
L=test-results/evidence/logs; mkdir -p "$L" test-results/raw
run() { local n=$1; shift; local t0=$SECONDS; "$@" >"$L/$n.log" 2>&1; local rc=$?
  echo "--- $n EXIT $rc $((SECONDS-t0))s" >>test-results/raw/stages.txt; echo "$n $rc"; }
run ops-check ./pao ops check
run gen-check ./pao gen --check
run security ./pao security
run perf ./pao perf
run e2e ./pao test e2e
