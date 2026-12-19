#!/usr/bin/env bash
# Dart/Flutter stages of ./pao ci with a per-test JSON report per package.
set -uo pipefail
source /tmp/qaenv.sh
export PAO_ROOT=/home/user/PAO
R=$PAO_ROOT/test-results/raw; L=$PAO_ROOT/test-results/evidence/logs; F=$PAO_ROOT/Frontend
mkdir -p "$R/dart" "$L"
stage() { local name=$1; shift; "$@" >"$L/$name.log" 2>&1; echo "$name EXIT $?" >>"$R/stages.txt"; }
cd "$F"
stage dart-pub-get flutter pub get
stage dart-format dart format --output=none --set-exit-if-changed .
stage dart-analyze dart analyze --fatal-infos .
for pkg in apps/* packages/*; do
  [[ -f $pkg/pubspec.yaml ]] || continue
  n=${pkg//\//-}
  [[ ${pkg##*/} == pao_api ]] || stage "dart-metrics-$n" bash -c "cd $pkg && dart run dart_code_linter:metrics analyze lib --fatal-style --fatal-performance --fatal-warnings"
done
for pkg in apps/* packages/*; do
  [[ -d $pkg/test ]] || continue
  n=${pkg//\//-}
  (cd "$pkg" && flutter test --coverage --no-pub --reporter json >"$R/dart/$n.json" 2>"$L/dart-test-$n.stderr.log"); echo "dart-test-$n EXIT $?" >>"$R/stages.txt"
done
stage shell-lint bash -c "source $PAO_ROOT/tools/lib/common.sh; source $PAO_ROOT/tools/lib/lint.sh; INFRA=$PAO_ROOT/infra; APP_JOURNEYS=$F/e2e; BACKEND=$PAO_ROOT/Backend; lint_shell"
stage dart-sizes bash -c "source $PAO_ROOT/tools/lib/common.sh; source $PAO_ROOT/tools/lib/lint.sh; check_file_sizes && check_motion"
stage cli-bats bats $PAO_ROOT/tools/cli
stage dart-cover bash -c "cd $PAO_ROOT && source tools/lib/common.sh && source tools/lib/cover.sh && mkdir -p out/coverage && printf '# Coverage\n' > out/coverage/summary.md && cover_dart"
echo DART_DONE >>"$R/stages.txt"
