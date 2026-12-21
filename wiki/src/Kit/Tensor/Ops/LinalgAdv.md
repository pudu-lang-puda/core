---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgAdv.pudu
---

# `Kit.Tensor.Ops.LinalgAdv`

Advanced linear algebra routines: `luSolve`, polar decomposition (`polar`), symmetric positive semi-definite matrix square root (`matrixSqrth`), row-wise `vecdot`, truncated `svdLowrank`, centered `pcaLowrank`, matrix norms (`matrixNorm`), and Einstein summation (`einsum2`).

## Exports

- `MatrixNormKind`, `PolarFactor`
- `luSolve`, `polar`, `matrixSqrth`, `vecdot`
- `svdLowrank`, `pcaLowrank`, `matrixNorm`, `einsum2`

## Grill Log

- **Q**: How does `polar` guarantee orthogonality of `U` and PSD property of `P`?
  **A**: Computes thin SVD $A = U_s \Sigma V_s^\top$ and returns $U = U_s V_s^\top$, $P = V_s \Sigma V_s^\top$.

## Referenced by

- [[src/Kit/Tensor/README]]
