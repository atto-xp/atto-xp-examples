# Runnable host counter CLI

`node bin/counter.mjs add:40 add:2` prints `42`. The process runs
real JavaScript host reference logic and exits nonzero on malformed actions,
reset misuse, out-of-bounds results, or unbounded action sequences.
`node --test tests/*.test.mjs` spawns it as a child process.

Native C counter execution is independently implemented and tested in
`atto-xp/atto-xp-abi`; this repository does **not** copy or embed the private
library and does not compile or run a `.atto` guest. Corresponding source-level
semantics are kept in `src/counter_protocol.atto`.
