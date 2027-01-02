#!/usr/bin/env bash
# Recompiles the apps that are Atto processes into guest/<app>.ll. Usage:
#   ATTOXP_COMPILER=atto-llvm ATTOXP_COMPILER_SOURCE_HEAD=<commit> regen-process-apps.sh [APP...]
# Unlike the apps of regen-guests.sh, these use actors and need the Atto runtime of
# atto-source.llvm to link.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
compiler="${ATTOXP_COMPILER:?names the atto-llvm compiler}"
commit="${ATTOXP_COMPILER_SOURCE_HEAD:?is the commit of atto-source.llvm it was built from}"
[[ "$commit" =~ ^[0-9a-f]{40}$ ]] || { echo "regen: $commit is not a full commit" >&2; exit 2; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
[ "$#" -gt 0 ] || set -- todo
for app in "$@"; do
  "$compiler" --emit-nominal-llvm-v1 "apps/$app/main.atto" -o "guest/$app.ll"
  cat > "guest/$app.provenance.json" <<JSON
{
  "schema": "attolang.atto-xp.process-provenance/1",
  "app": "$app",
  "compilerBackend": "llvm",
  "compilerSourceCommit": "$commit",
  "compilerBinarySha256": "$(sha "$(command -v "$compiler")")",
  "sources": {
    "apps/$app/main.atto": "$(sha "apps/$app/main.atto")",
    "vendor/attoxp/atto-xp-ui/src/process/screens.atto": "$(sha vendor/attoxp/atto-xp-ui/src/process/screens.atto)"
  },
  "irSha256": "$(sha "guest/$app.ll")"
}
JSON
  echo "regen: updated guest/$app.ll"
done
