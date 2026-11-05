# AttoXP Examples

Small cross-target AttoLang guest programs for ABI and UI acceptance.

**Status:** `apps/counter` and `apps/navigation` provide AttoLang sources, committed LLVM IR and headless C ABI tests. Native widget rendering on every desktop/mobile target has **not** been established by these tests. `axp run --target macos --app apps/counter` requires a separately built platform adapter.


## Scope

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
