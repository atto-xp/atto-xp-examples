# Checked expression trap preservation

Three full-width bit-vector obligations establish cancellation and identity for admitted intermediate results. Three satisfiable witnesses show ordinary evaluation and both cancellation expressions with a failing first operation. A compiler must not simplify `(a+b)-b` or `(a-b)+b` to `a` unless it preserves the first checked operation or establishes its representability. These laws concern evaluated pure scalar operands; expression evaluation and side effects are separate obligations. MODEL_ONLY; not a proof of a compiler pass.
