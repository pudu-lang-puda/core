---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgAdv.pudu
---

# `Kit.Tensor.Ops.LinalgAdv`

Advanced linear algebra routines: `luSolve`, polar decomposition (`polar`), symmetric positive semi-definite matrix square root (`matrixSqrth`), row-wise `vecdot`, truncated `svdLowrank`, centered `pcaLowrank`, matrix norms (`matrixNorm`), and Einstein summation over two operands (`einsum2`, which evaluates through [[src/Kit/Tensor/Ops/Einsum]]).

## Exports

- `MatrixNormKind`, `PolarFactor`
- `luSolve`, `polar`, `matrixSqrth`, `vecdot`
- `svdLowrank`, `pcaLowrank`, `matrixNorm`, `einsum2`

### Governance

- Matrix norms read `Elementary.larger`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: How does `polar` guarantee orthogonality of `U` and PSD property of `P`?
  **A**: Computes thin SVD $A = U_s \Sigma V_s^\top$ and returns $U = U_s V_s^\top$, $P = V_s \Sigma V_s^\top$.
- **Q**: Why does `einsum2` evaluate through `Einsum` instead of its own cases?
  **A**: It evaluates any two-operand equation through `Einsum`, so every equation that `Einsum` accepts is accepted here. _Rationale:_ one parser and one chain of products. _Rejected:_ a fixed list of equation strings, which refuses any equation not on it and repeats the products. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[src/Kit/Tensor/Ops/Einsum]]
- [[test/Kit/LinearReferenceTest]]
