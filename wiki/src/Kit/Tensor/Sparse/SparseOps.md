---
type: module
unit: tensor
tier: Sparse
source: src/Kit/Tensor/Sparse/SparseOps.pudu
---

# `Kit.Tensor.Sparse.SparseOps`

Coordinate-list (COO) sparse matrices, coalescing, COO/CSR conversion, `spdiags`, `sparseMask`, Sampled Dense-Dense Matrix Multiplication (`sampledAddmm`), and sparse linear solve (`spsolve`).

## Exports

- `CooMatrix`
- `cooFromDense`, `cooToDense`, `coalesce`, `cooToCsr`
- `spdiags`, `sparseMask`, `sampledAddmm`, `spsolve`

## Grill Log

- **Q**: Why does `sampledAddmm` iterate only over `mask.rowPtrs` / `mask.colIndices`?
  **A**: Achieves $O(\text{nnz} \cdot K)$ complexity instead of computing the full $M \times N$ dense product.

## Referenced by

- [[src/Kit/Tensor/README]]
