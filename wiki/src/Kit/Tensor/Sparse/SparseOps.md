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

## Contract

- `cooFromDense` drops an entry only when its magnitude is at most the tolerance it is given. A NaN entry is stored, so `cooToDense` returns it.
- `spdiags` reads the entries of a diagonal in order from its start. For an offset above the main diagonal the first entry lies in the first row, and for an offset below it the first entry lies in the first column.

## Grill Log

- **Q**: Why does `sampledAddmm` iterate only over `mask.rowPtrs` / `mask.colIndices`?
  **A**: Achieves $O(\text{nnz} \cdot K)$ complexity instead of computing the full $M \times N$ dense product.

## Referenced by

- [[src/Kit/Tensor/README]]
