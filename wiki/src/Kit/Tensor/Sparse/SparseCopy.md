---
type: module
path: "@root/src/Kit/Tensor/Sparse/SparseCopy.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, sparse, copy, resize]
aliases: [SparseCopy, Sparse Copy]
---

# SparseCopy

> `@Kit.Tensor.Sparse.SparseCopy`: Contiguous tensor copies of sparse index/value buffers and functional sparse matrix resizing over `CsrMatrix`, `CscMatrix`, and `CooMatrix`.

## Purpose

Exposes tensor-returning contiguous copy accessors for sparse index and value buffers (`ccolIndicesCopy`, `colIndicesCopy`, `crowIndicesCopy`, `indicesCopy`, `rowIndicesCopy`, `valuesCopy`) and functional COO sparse matrix resizing operations (`resizeAsSparse`, `sparseResize`, `sparseResizeAndClear`).

## Interface

### Signatures

```pudu
export fn ccolIndicesCopy(matrix: &CscMatrix) -> Result[Tensor, KitError]
export fn colIndicesCopy(matrix: &CsrMatrix) -> Result[Tensor, KitError]
export fn crowIndicesCopy(matrix: &CsrMatrix) -> Result[Tensor, KitError]
export fn indicesCopy(matrix: &CooMatrix) -> Result[Tensor, KitError]
export fn rowIndicesCopy(matrix: &CscMatrix) -> Result[Tensor, KitError]
export fn valuesCopy(matrix: &CooMatrix) -> Result[Tensor, KitError]
export fn resizeAsSparse(matrix: &CooMatrix, template: &CooMatrix) -> Result[CooMatrix, KitError]
export fn sparseResize(matrix: &CooMatrix, rows: Int, cols: Int) -> Result[CooMatrix, KitError]
export fn sparseResizeAndClear(matrix: &CooMatrix, rows: Int, cols: Int) -> Result[CooMatrix, KitError]
```

### Governance

- Lives in `tensor` tier `Sparse`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.Storage.*`, and `Kit.Tensor.Sparse.*`.
- All index-copy functions materialize fresh contiguous `Int64` tensors (`[len]` for 1D pointers/indices and `[2, nnz]` for COO `indicesCopy`).
- `valuesCopy` materializes a fresh contiguous `[nnz]` tensor preserving `matrix.dtype`.
- All functions validate structural invariants before copying or resizing.

### Linkage

- **Requires:** `Std.Math.Float`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Tensor.Sparse.Csr`, `Kit.Tensor.Sparse.Formats`, `Kit.Tensor.Sparse.SparseOps`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Do not silently drop out-of-bounds entries in `sparseResize` or `resizeAsSparse`; return `OutOfBounds` if existing stored coordinates exceed the new dimensions.
- Do not accept negative dimensions or structurally invalid CSR/CSC/COO matrices.

## Depth

DEPTH DEEP. Complete sparse index/value tensor-copy and COO resize surface with strict invariant enforcement.

## Grill Log

- **Q:** What dtype and shape should the sparse index copy functions produce?
  **A:** Contiguous `Dtypes.Int64` tensors: `[cols + 1]` for `ccolIndicesCopy`, `[nnz]` for `colIndicesCopy` and `rowIndicesCopy`, `[rows + 1]` for `crowIndicesCopy`, and `[2, nnz]` (row 0 = row indices, row 1 = column indices) for `indicesCopy`. _Rationale:_ matches standard sparse tensor index conventions and `Kit.Core.Types.DType.Int64`. _Rejected:_ returning raw `Array[Int]`, which is already provided by `Kit.Tensor.Sparse.Formats`. **RESOLVED**
- **Q:** How should `sparseResize` handle existing entries when shrinking below a stored coordinate?
  **A:** Fail with `Error.OutOfBounds` rather than silently discarding stored non-zeros; callers wanting an empty resized matrix use `sparseResizeAndClear`. _Rationale:_ prevents silent data loss and enforces the validation contract. _Rejected:_ silently filtering out coordinates outside the new bounds. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
