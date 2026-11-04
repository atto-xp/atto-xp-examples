# AttoXP experimental LLVM scalar compiler and guest test

`tools/llvm_scalar_compiler.mjs` is an independently authored **small real
compiler** from a deliberately limited AttoLang scalar syntax to LLVM IR.

`node --test tests/llvm_scalar_compiler.test.mjs`:
- Parses `src/llvm_counter.atto`, including two pure calls and scalar addition.
- Lowers typed i64 operations to LLVM checked-overflow intrinsics.
- Invokes `clang` to link actual executables at `-O0` and `-O2`.
- Executes both native binaries and requires exit status **42**.
- Executes an overflow guest and requires failure instead of wrapping.
- Rejects unsupported syntax, unknown calls, wrong arity, duplicate functions
  and recursive call cycles without emitting code.

This independent subset is **not the official `oreslang-llvmc`** and is NOT
evidence that the full AttoLang language is implemented. It handles pure i64
functions and expressions only; it does not handle actors, generics, imports,
non-scalar values, UI, async, or the AttoXP C ABI. The actual compiler's
corresponding native guest conformance tests are in
https://github.com/ores-truffle-oreslang/oreslang-source.llvm/pull/1353
and need their own stepful run before official LLVM parity can be claimed.

Only a small program return (42) is observed via OS exit status. Exhaustive
i64 result parity needs a typed C ABI/result witness, not exit status alone.
