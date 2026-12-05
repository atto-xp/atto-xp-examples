# Checked i64 subtraction model

Six QF_BV obligations cover overflow equivalence, identity, self-subtraction, the unique nonrepresentable negation, and conditional lowering of subtraction to addition. Two witnesses establish an ordinary negative result and the MIN - MIN case, which succeeds despite MIN's negation overflowing. Consequently `a - b` cannot in general be rewritten as checked `a + (-b)` without preserving intermediate trap semantics. The model describes evaluated scalar values, not expression effects or production compiler refinement. Evidence class: MODEL_ONLY.
