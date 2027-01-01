# AttoXP Examples

Small cross-target AttoLang guest programs for ABI and UI acceptance.

**Status:** `apps/counter`, `apps/navigation`, `apps/volume` (a slider), `apps/theme` (a switch) and `apps/greeting` (a text field) are `.atto` UI-state examples. `apps/slider`, `apps/field` and `apps/press` are test apps the platform repositories run on their native sliders and text fields; `guest/` holds committed LLVM IR for the C ABI harness. `make test` links and executes that IR at `-O0` and `-O2` with Clang, and runs Node host tests. This is **not** evidence of compiler reproducibility from the current AttoLang toolchain, a running platform widget, or iOS/Android simulator/device execution. See the separate platform repositories for their reported widget smoke evidence. The IR integrity tests check legacy recorded hashes only, not authenticated source provenance; migration to provenance /2 remains tracked in issue #7.


## Scope

## Production compiler + native runtime verification

`make test` continues to test committed LLVM IR as a reference fixture.
`make regen` recompiles `apps/volume`, `apps/theme`, `apps/slider`, `apps/greeting`, `apps/field`
and `apps/press` into `guest/` and needs `axp` and `ATTOXP_COMPILER`. `counter` and `navigation`
stay on their old build until issue #7 is settled, and the provenance test fails if they are rebuilt.
`make test-compiled-guest` is a **distinct, fail-closed gate**: it compiles
`main.atto` in `apps/counter`, `apps/navigation`, `apps/volume`, `apps/theme`,
`apps/slider`, `apps/greeting`, `apps/field` and `apps/press` with an
operator-supplied official LLVM compiler, links each generated guest to the
production AttoXP ABI and native runtime, and executes the recording-adapter
host tests under Clang `-O0` and `-O2`.

The gate requires `ATTOXP_WORKSPACE` (sibling `atto-xp-runtime` and
`atto-xp-abi` checkouts), `ATTOXP_COMPILER`, `ATTOXP_COMPILER_SHA256`,
`ATTOXP_COMPILER_SOURCE_HEAD`, `ATTOXP_EXAMPLES_HEAD`,
`ATTOXP_RUNTIME_HEAD`, and `ATTOXP_ABI_HEAD`. It refuses missing pins,
mismatched checkouts, locally modified inputs, and any attempt to use the
checked-in `guest/*.ll` instead of real compiler output.

It verifies actual state changes and lifecycle safety in the native runtime,
**not** Android Views, UIKit, GTK4, Win32, simulator execution or signed devices.


A headless counter source oracle first; later a real platform view, navigation, lifecycle and capability denial demonstrations.

## First AttoLang source

`src/counter.atto` — Pure counter guest entrypoint returning 42; does not print, link or open a native view.

## First acceptance milestone

Compile the same .atto source through LLVM, link a real adapter and execute on iOS Simulator and Android Emulator; distinguish guest from host result.

## Project conventions

- Language: **AttoLang**, source extension `.atto`. Legacy `.ores` and older repository naming remain compatibility concerns outside this seed.
- Status per target, and what is not done: [STATUS.md](https://github.com/atto-xp/atto-xp-docs/blob/main/docs/STATUS.md). `.atto` files under `src/` are still pure policy references unless stated otherwise.
- Every native mutation must execute on the platform UI thread, after fresh lifecycle/ownership and relevant permission checks. Messages carry serializable values only, never native views or functions.
- Evidence classes are separate: source/host reference, ABI link, compiler-produced guest, simulator/emulator, and physical device. Zero-step CI is `NOT_EXECUTED`.

## Tracking and dependencies

See [M0 security and evidence gates](https://github.com/ores-truffle-oreslang/oreslang-platform-conformance/issues/329) and its [draft conformance contract](https://github.com/ores-truffle-oreslang/oreslang-platform-conformance/pull/330). Native and compiler work depends on existing AttoLang LLVM, Java/GraalVM, Wasm, .NET and Forge repositories; this repository does not fork a compiler. Cross-organization copying of private code is not authorized merely by linking these resources.
