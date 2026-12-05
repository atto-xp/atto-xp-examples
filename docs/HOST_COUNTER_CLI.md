# Runnable host counter CLI

`node bin/counter.mjs add:40 add:2` prints `42`. The process runs
real JavaScript host reference logic and exits nonzero on malformed actions,
reset misuse, out-of-bounds results, or unbounded action sequences.
`node --test tests/*.test.mjs` spawns it as a child process.

Native C counter execution is independently implemented and tested in
`atto-xp/atto-xp-abi`; this repository does **not** copy or embed the private
library and does not compile or run a `.atto` guest. Corresponding source-level
semantics are kept in `src/counter_protocol.atto`.

## Machine-readable result

Use `--json` as the **first** argument to request a single canonical JSON
record, without changing the bounded counter operation rules:

```sh
node bin/counter.mjs --json add:40 add:2
# {"schema":"attoxp.counter-result/1","state":42,"operationCount":2}
```

This result is a **Node host reference outcome**, not compiled AttoLang guest
output or native adapter evidence. Invalid operations still exit with code 2
and produce no stdout, including in JSON mode.
