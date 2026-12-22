---
type: module
unit: tensor
tier: Compose
source: src/Kit/Tensor/Compose/Combine.pudu
---

# `Kit.Tensor.Compose.Combine`

Higher-order tensor composition, masked selection and fill, 2D gather/scatter, Kronecker and cross products, pairwise Minkowski distances (`cdist`, `pdist`), and generalized tensor contraction (`tensordot`).

## Exports

- `vstack`, `hstack`, `dstack`
- `maskedSelect`, `maskedFill`
- `gather`, `scatter`
- `kron`, `cross`, `vdot`
- `cdist`, `pdist`, `tensordot`

### Governance

- Distances read `Elementary.sqrt` and `Elementary.power`, so an undefined element gives an undefined distance.

## Grill Log

- **Q**: Why does `tensordot` lower to `Linalg.matmul`?
  **A**: Reuses the blocked SIMD matmul kernel instead of implementing a separate nested-loop contraction.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p >= 1.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p >= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
