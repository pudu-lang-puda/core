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

## Grill Log

- **Q**: Why does `tensordot` lower to `Linalg.matmul`?
  **A**: Reuses the blocked SIMD matmul kernel instead of implementing a separate nested-loop contraction.

## Referenced by

- [[src/Kit/Tensor/README]]
