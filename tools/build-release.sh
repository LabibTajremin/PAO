#!/usr/bin/env bash
# build-release.sh — one release build of one app for one flavour (docs/guides/release.md).
#
#   tools/build-release.sh <customer|partner|admin> <dev|staging|prod> [target]
#
# target: appbundle (default for the mobile apps), apk, ipa, linux, web (admin only).
# Non-secret settings come from Frontend/apps/<app>/config/<flavour>.json; keys that
# must stay out of the repo are read from the environment when set:
#   PAO_FCM_API_KEY, PAO_FCM_APP_ID, PAO_FCM_SENDER_ID,
#   PAO_FCM_PROJECT_ID, PAO_PIN_SHA256, PAO_SENTRY_DSN, PAO_BUILD_NUMBER,
#   PAO_WEB_BASE_HREF, PAO_IOS_EXPORT_OPTIONS, PAO_BUILD_NAME (the version users see,
#   e.g. 1.0 for an owner release; the pubspec version otherwise).
# Firebase issues one App ID per platform and app, so PAO_FCM_APP_ID_<APP>_<ANDROID|IOS>
# (e.g. PAO_FCM_APP_ID_CUSTOMER_IOS) wins over PAO_FCM_APP_ID when set (ADR-0036).
# An unset or empty value leaves its feature off: no push, no pinning, no Sentry.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app="${1:-}" flavour="${2:-}"
case "$app" in customer | partner | admin) ;; *) echo "usage: $0 <customer|partner|admin> <dev|staging|prod> [target]" >&2 && exit 2 ;; esac
case "$flavour" in dev | staging | prod) ;; *) echo "unknown flavour: $flavour" >&2 && exit 2 ;; esac
default_target=appbundle
[[ "$app" == admin ]] && default_target=web
target="${3:-$default_target}"

dir="$root/Frontend/apps/$app"
args=(--release "--dart-define-from-file=config/$flavour.json")
[[ -n "${PAO_BUILD_NUMBER:-}" ]] && args+=("--build-number=$PAO_BUILD_NUMBER")
[[ -n "${PAO_BUILD_NAME:-}" ]] && args+=("--build-name=$PAO_BUILD_NAME")
platform=ANDROID
[[ "$target" == ipa ]] && platform=IOS
# macOS runners ship bash 3.2, which has no ${var^^}.
platform_app_id="PAO_FCM_APP_ID_$(printf %s "$app" | tr '[:lower:]' '[:upper:]')_${platform}"
for key in PAO_FCM_API_KEY PAO_FCM_APP_ID PAO_FCM_SENDER_ID PAO_FCM_PROJECT_ID PAO_PIN_SHA256 PAO_SENTRY_DSN; do
  value="${!key:-}"
  if [[ "$key" == PAO_FCM_APP_ID && -n "${!platform_app_id:-}" ]]; then value="${!platform_app_id}"; fi
  if [[ -n "$value" ]]; then args+=("--dart-define=$key=$value"); fi
done

case "$target" in
  web)
    [[ "$app" == admin ]] || { echo "only the admin app builds for web" >&2 && exit 2; }
    # --csp avoids eval-style code and the local CanvasKit avoids a third-party
    # script origin, so the panel runs under the strict policy in docs/guides/release.md.
    args+=(--csp --no-web-resources-cdn --no-source-maps "--base-href=${PAO_WEB_BASE_HREF:-/}")
    ;;
  appbundle | apk | ipa)
    [[ "$app" != admin ]] || { echo "the admin app builds for web only" >&2 && exit 2; }
    # Obfuscated release code; the symbols stay with CI to decode crash reports.
    args+=("--flavor=$flavour" --obfuscate "--split-debug-info=build/symbols/$flavour")
    if [[ "$target" == ipa ]]; then
      if [[ -n "${PAO_IOS_EXPORT_OPTIONS:-}" ]]; then
        args+=("--export-options-plist=$PAO_IOS_EXPORT_OPTIONS")
      else
        args+=(--no-codesign)
      fi
    fi
    ;;
  linux) args+=("--flavor=$flavour") ;;
  *) echo "unknown target: $target" >&2 && exit 2 ;;
esac

cd "$dir"
# livekit_ffi's build hook fetches its native library from GitHub releases in one
# 60-second attempt, so a slow release host fails the whole build (CI run of 2b9ee4e).
# Only that failure is retried; any other build error stops at once.
log="$(mktemp)"
trap 'rm -f "$log"' EXIT
for attempt in 1 2 3; do
  if flutter build "$target" "${args[@]}" 2>&1 | tee "$log"; then break; fi
  if ((attempt < 3)) && grep -q "Building assets for package:livekit_ffi failed" "$log" &&
    grep -q "_downloadAndVerify" "$log"; then
    echo "::warning::livekit_ffi native library download failed (attempt $attempt), retrying"
    sleep $((attempt * 30))
    continue
  fi
  exit 1
done

# shellcheck source=/dev/null
source "$root/tools/lib/release_name.sh"
version="$(release_version pubspec.yaml "${PAO_BUILD_NUMBER:-}")"
case "$target" in
  apk) built="build/app/outputs/flutter-apk/app-$flavour-release.apk" ext=apk ;;
  appbundle) built="build/app/outputs/bundle/${flavour}Release/app-$flavour-release.aab" ext=aab ;;
  *) exit 0 ;;
esac
mkdir -p build/release
named="build/release/$(release_name "$app" "$flavour" "$version" "$ext")"
cp "$built" "$named"
echo "release file: Frontend/apps/$app/$named"
