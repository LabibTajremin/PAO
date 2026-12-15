# shellcheck shell=bash
# release_name.sh — file names of mobile release builds (docs/guides/release.md).
# Sourced by tools/build-release.sh and the CLI tests; no side effects.
#
# Flutter writes app-<flavour>-release.apk for both apps, so two downloads of
# different apps look the same. Every release file carries the app, the flavour
# and the version instead.

# release_version <pubspec.yaml> [build number] — x.y.z-n, the build number
# from the argument when given, else from the pubspec.
release_version() {
  local line version build
  line="$(grep -m1 '^version:' "$1")" || return 1
  version="${line#version:}"
  version="${version// /}"
  build="${2:-${version#*+}}"
  [[ "$version" == *+* ]] || build="${2:-0}"
  printf '%s-%s\n' "${version%%+*}" "$build"
}

# release_name <app> <flavour> <version> <ext> — e.g. pao-partner-prod-1.2.0-45.apk
release_name() {
  printf 'pao-%s-%s-%s.%s\n' "$1" "$2" "$3" "$4"
}

# next_release [last tag] — the version the next owner release gets: 1.0 first, then the
# minor number goes up by one (v1.0 → 1.1, v1.9 → 1.10). The owner names releases this way.
next_release() {
  local last="${1#v}"
  if [[ -z "$last" ]]; then
    echo "1.0"
    return
  fi
  [[ "$last" =~ ^([0-9]+)\.([0-9]+)$ ]] || return 1
  echo "${BASH_REMATCH[1]}.$((BASH_REMATCH[2] + 1))"
}

# release_code <x.y> — the Android versionCode of a release. Android installs an APK over an
# older one only when this is higher; CI builds number from the run count, so releases start
# far above it and every later release is higher still.
release_code() {
  [[ "$1" =~ ^([0-9]+)\.([0-9]+)$ ]] || return 1
  echo "$((BASH_REMATCH[1] * 100000 + BASH_REMATCH[2] * 100))"
}
