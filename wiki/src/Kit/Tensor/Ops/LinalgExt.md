---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgExt.pudu
---

# `Kit.Tensor.Ops.LinalgExt`

Extended linear algebra operations built on `Kit.Tensor.Ops.Decomp`, `Kit.Tensor.Ops.Eigen`, and `Kit.Tensor.Ops.Linalg`.

## Exports

- `SlogdetResult`
- `svdvals`, `eigvalsh`, `matrixRank`, `cond`
- `pinv`, `lstsq`, `matrixPower`, `slogdet`
- `solveTriangular`, `multiDot`, `vectorNorm`

## Grill Log

- **Q**: Why does `pinv` compute `V * diag(1/s) * U^T` directly instead of allocating a diagonal matrix?
  **A**: Avoids an intermediate `[k, k]` matrix allocation while enforcing the `rcond * s_max` singular-value threshold cleanly.

## Referenced by

- [[src/Kit/Tensor/README]]
