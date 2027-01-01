#!/usr/bin/env bash
# Recompiles apps and installs the result as guest/<app>.ll and
# guest/<app>.provenance.json. Usage: regen-guests.sh <app>...
#
# axp writes each build to generations/<app>/<id>/ and records the newest id in
# <app>.current. This repo commits only the flat files, so build elsewhere and
# copy the recorded build. guest/ changes only if every app compiles.
set -euo pipefail
export LC_ALL=C
root="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$root"
axp="${AXP:-axp}"
fail() { echo "regen: $*" >&2; exit 1; }
sha() {
  if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1
  fi
}
[ "$#" -gt 0 ] || fail "name at least one app"
for app in "$@"; do
  [[ "$app" =~ ^[A-Za-z0-9_-]+$ && -f "apps/$app/main.atto" ]] || fail "no such app: $app"
done

mkdir -p .build
out="$(mktemp -d "$root/.build/regen.XXXXXX")"
trap 'rm -rf -- "$out"' EXIT
for app in "$@"; do
  "$axp" compile "apps/$app" --out "$out"
  { read -r format && read -r id; } <"$out/$app.current" || fail "$app: unreadable $app.current"
  [[ "$format" == atto-xp-generation-v1 && "$id" =~ ^[0-9a-f]{64}$ ]] ||
    fail "$app: unexpected $app.current; has axp changed its output format?"
  built="$out/generations/$app/$id"
  grep -qF "\"irSha256\": \"$(sha "$built/$app.ll")\"" "$built/$app.provenance.json" ||
    fail "$app: compiled IR does not match its provenance"
  mv "$built/$app.ll" "$built/$app.provenance.json" "$out/"
done
for app in "$@"; do
  cp "$out/$app.ll" "$out/$app.provenance.json" guest/
  echo "regen: updated guest/$app.ll and guest/$app.provenance.json"
done
