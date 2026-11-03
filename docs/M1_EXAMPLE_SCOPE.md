# Counter acceptance sequence

1. Current: pure `.atto` return-value program and bounded state/route reducers.
2. Compile `src/counter.atto` with the exact LLVM head; record binary digest.
3. Execute compiled guest and independently verify returned integer 42.
4. Link the reviewed native ABI and use queued data-only UI transactions.
5. Run the counter app on both iOS Simulator and Android Emulator.
6. Capture physical-device results separately.

`node --test` checks a JavaScript host reference, not AttoLang parser,
typechecker, linker or guest execution. Every later stage requires its own
stepful receipt. Native widgets are not implemented in this repo.
