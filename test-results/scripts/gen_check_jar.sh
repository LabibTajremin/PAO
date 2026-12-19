#!/usr/bin/env bash
# Same steps as `./pao gen --check`, run in a scratch copy of HEAD with the
# openapi-generator 7.16.0 jar instead of its Docker image (Docker Hub rate-limited here).
set -euo pipefail
src="$(cd "$(dirname "$0")/../.." && pwd)"; w=/tmp/genchk; rm -rf "$w"; mkdir -p "$w"
git -C "$src" archive HEAD | tar -x -C "$w"; cd "$w"; git init -q; git add -A; git -c user.email=qa@local -c user.name=qa commit -qm base
Backend/scripts/gen-spec.sh >/dev/null; Backend/scripts/gen-db-bundle.sh >/dev/null
out=Frontend/packages/pao_api; find "$out/lib" -name '*.dart' -delete
java -jar /tmp/tools/oag.jar generate -i Backend/src/PAO.Core/Spec/openapi.gen.yaml -g dart-dio -o "$out" \
  --global-property apiTests=false,modelTests=false,apiDocs=false,modelDocs=false --type-mappings=date=String \
  --additional-properties=pubName=pao_api,serializationLibrary=json_serializable,dateLibrary=core,equalityCheckMethod=equatable >/dev/null
rm -rf "$out/doc" "$out/test"; (cd Frontend && flutter pub get >/dev/null)
(cd "$out" && dart run build_runner build --delete-conflicting-outputs >/dev/null); dart format "$out/lib" >/dev/null
while IFS= read -r cfg; do (cd "$(dirname "$cfg")" && flutter gen-l10n >/dev/null); done < <(find Frontend/packages Frontend/apps -maxdepth 2 -name l10n.yaml)
git status --short | grep -v '^??.*\(\.dart_tool\|pubspec_overrides\|\.flutter-plugins\)' || true
git diff --stat | tail -3; [ -z "$(git status --porcelain -- Backend Frontend/packages/pao_api/lib Frontend/packages/pao_l10n)" ] && echo "GEN UP TO DATE"
