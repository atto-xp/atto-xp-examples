# Checked signed i64 addition: mathematical model

The independent QF_BV model uses a 65-bit sign-extended exact sum of two
64-bit operands. It checks signed overflow detection, exact representation
of successful sums, identity, commutativity and conditional reassociation.
A satisfiable witness establishes that reassociation is not generally
permitted for trapping addition: an intermediate may overflow in one
order even when the other order succeeds. The ordinary 40 + 2 witness
also establishes a successful result.

These are arithmetic-model laws over all fixed-width inputs, not a proof
of the AttoLang compiler, LLVM intrinsic translation, optimizer pipeline,
panic behavior, side-effect order, or native runtime. In particular,
commutativity of already evaluated values does not authorize reordering
side-effecting expressions. The restricted scalar frontend's executable
tests remain separate.

Run `z3 -smt2 formal/checked-i64-addition.smt2`. Exactly five UNSAT
results followed by two SAT results are required. Local libz3 execution
matched this sequence on blob 8b3a568f14e316757c753d7e9e15e9e38d6f49ee.
Evidence class: MODEL_ONLY.
