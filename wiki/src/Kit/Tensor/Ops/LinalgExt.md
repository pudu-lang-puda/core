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

### Governance

- Norms read `Elementary.larger`, `Elementary.power`, and `Elementary.sqrt`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: Why does `pinv` compute `V * diag(1/s) * U^T` directly instead of allocating a diagonal matrix?
  **A**: Avoids an intermediate `[k, k]` matrix allocation while enforcing the `rcond * s_max` singular-value threshold cleanly.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(tol >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(tol >= 0.0)`, `!(rcond >= 0.0)`, `!(ord >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
