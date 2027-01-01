#!/usr/bin/env bash
# Exact-checkout real compiler -> guest IR -> AttoXP ABI/native runtime host test.
# Evidence: compiler-backed native HOST adapter, NOT UIKit/Android/GTK/Win32.
set -euo pipefail
export LC_ALL=C
root="$(cd "$(dirname "$0")/.." && pwd -P)"
: "${ATTOXP_WORKSPACE:?sibling repo checkout directory required}"
: "${ATTOXP_COMPILER:?absolute path to real oreslang-llvmc required}"
: "${ATTOXP_COMPILER_SHA256:?approved compiler binary SHA256 required}"
: "${ATTOXP_COMPILER_SOURCE_HEAD:?exact compiler source HEAD required}"
: "${ATTOXP_EXAMPLES_HEAD:?exact examples source HEAD required}"
: "${ATTOXP_RUNTIME_HEAD:?exact runtime source HEAD required}"
: "${ATTOXP_ABI_HEAD:?exact ABI source HEAD required}"
[[ "$ATTOXP_COMPILER" = /* && -f "$ATTOXP_COMPILER" &&
   -x "$ATTOXP_COMPILER" && ! -L "$ATTOXP_COMPILER" ]] ||
  { echo "compiler must be an absolute regular executable, not a symlink" >&2; exit 2; }
[[ "$ATTOXP_COMPILER_SHA256" =~ ^[a-f0-9]{64}$ ]] ||
  { echo "invalid compiler SHA256" >&2; exit 2; }
for v in ATTOXP_COMPILER_SOURCE_HEAD ATTOXP_EXAMPLES_HEAD ATTOXP_RUNTIME_HEAD ATTOXP_ABI_HEAD; do
  [[ "${!v}" =~ ^[a-f0-9]{40}$ ]] || { echo "invalid $v" >&2; exit 2; }
done
compiler_dir="$(dirname "$ATTOXP_COMPILER")"
abi="$ATTOXP_WORKSPACE/atto-xp-abi"
runtime="$ATTOXP_WORKSPACE/atto-xp-runtime"
for pair in \
  "$root $ATTOXP_EXAMPLES_HEAD" \
  "$abi $ATTOXP_ABI_HEAD" \
  "$runtime $ATTOXP_RUNTIME_HEAD" \
  "$compiler_dir $ATTOXP_COMPILER_SOURCE_HEAD"; do
  dir="${pair% *}"
  expected="${pair##* }"
  test "$(git -C "$dir" rev-parse HEAD)" = "$expected" ||
    { echo "Git HEAD mismatch at $dir" >&2; exit 2; }
  git -C "$dir" diff --quiet --
  git -C "$dir" diff --cached --quiet --
  test -z "$(git -C "$dir" ls-files --others --exclude-standard)" ||
    { echo "untracked inputs in $dir" >&2; exit 2; }
done
sha() {
  if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1
  fi
}
test "$(sha "$ATTOXP_COMPILER")" = "$ATTOXP_COMPILER_SHA256" ||
  { echo "compiler digest mismatch" >&2; exit 2; }
clang="${ATTOXP_CLANG:-clang}"
"$clang" --version >/dev/null
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
roots=(
  axp_guest_abi_major axp_guest_abi_minor axp_guest_init axp_guest_update
  axp_guest_node_count axp_guest_node_kind axp_guest_node_parent
  axp_guest_node_action axp_guest_node_text_len axp_guest_node_text_byte
)
flags=(--tree-shake)
for item in "${roots[@]}"; do flags+=("--tree-shake-root=$item"); done
includes=("-I$abi/include" "-I$runtime/include")
for name in counter navigation volume theme slider greeting field press; do
  source="$root/apps/$name/main.atto"
  "$ATTOXP_COMPILER" "${flags[@]}" --target=host "$source" \
    >"$tmp/$name.ll" 2>"$tmp/$name.stderr" || {
      cat "$tmp/$name.stderr" >&2; exit 1;
    }
  test -s "$tmp/$name.ll"
  test ! -s "$tmp/$name.stderr"
  macro="$(printf '%s' "$name" | tr '[:lower:]' '[:upper:]')"
  for opt in O0 O2; do
    "$clang" "-$opt" -Werror -Wno-override-module -x ir \
      -c "$tmp/$name.ll" -o "$tmp/$name-$opt.o"
    "$clang" -std=c11 -O1 -Wall -Wextra -Werror -pedantic -UNDEBUG \
      "-DAPP_$macro" "$root/tests/guest_abi_test.c" \
      "$tmp/$name-$opt.o" -o "$tmp/$name-$opt-abi"
    "$tmp/$name-$opt-abi"
    "$clang" -std=c11 -O1 -Wall -Wextra -Werror -pedantic -UNDEBUG -pthread \
      "${includes[@]}" "-DAPP_$macro" \
      "$runtime/native/attoxp_app.c" \
      "$runtime/native/attoxp_handle_table.c" \
      "$abi/native/attoxp_wire.c" \
      "$abi/native/attoxp_guest_glue.c" \
      "$root/tests/compiled_guest_runtime_test.c" \
      "$tmp/$name-$opt.o" -o "$tmp/$name-$opt-runtime"
    "$tmp/$name-$opt-runtime"
    echo "ATTOXP_COMPILER_GUEST_HOST_PASS app=$name opt=$opt"
  done
done
test "$(sha "$ATTOXP_COMPILER")" = "$ATTOXP_COMPILER_SHA256"
echo "ATTOXP_REAL_COMPILER_NATIVE_HOST_GATES=PASS (NOT GUI OR DEVICE)"
