#!/usr/bin/env bash
# Backend stages of ./pao ci, one at a time, each with a per-test xUnit XML report.
set -uo pipefail
source /tmp/qaenv.sh
R=/home/user/PAO/test-results/raw; L=/home/user/PAO/test-results/evidence/logs
OUT=/home/user/PAO/out/coverage/backend; mkdir -p "$R" "$L" "$OUT"
cd /home/user/PAO/Backend
settings=$PWD/coverage.config
stage() { local name=$1; shift; "$@" >"$L/$name.log" 2>&1; echo "$name EXIT $?" >>"$R/stages.txt"; }
#stage backend-format dotnet format ../PAO.sln --verify-no-changes
#stage backend-spec bash -c 'scripts/gen-spec.sh --check && scripts/gen-db-bundle.sh --check'
stage backend-gates dotnet test --output Detailed --project tests/PAO.UnitTests --no-build -- --filter-trait "Category=Gate"
stage backend-unit dotnet test --output Detailed --project tests/PAO.UnitTests --no-build -- --coverage --coverage-output-format cobertura --coverage-output "$OUT/unit.cobertura.xml" --coverage-settings "$settings"
stage backend-integration dotnet test --output Detailed --project tests/PAO.IntegrationTests --no-build -- --coverage --coverage-output-format cobertura --coverage-output "$OUT/integration.cobertura.xml" --coverage-settings "$settings"
stage backend-cover python3 -I scripts/coverage.py "$OUT/summary.md" "$OUT/unit.cobertura.xml" "$OUT/integration.cobertura.xml"
stage backend-smoke dotnet test --output Detailed --project tests/PAO.E2ETests --no-build -- --filter-not-trait "Category=Journey"
echo BACKEND_DONE >>"$R/stages.txt"
