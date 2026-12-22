---
type: module
path: "@root/src/Kit/Tensor/Sparse/Csr.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, sparse, csr]
aliases: [Csr, Sparse Matrix]
---

# Csr

> `@Kit.Tensor.Sparse.Csr`: Compressed Sparse Row (CSR) matrix representation, conversions, and sparse matrix products.

## Purpose

Provides memory-efficient 2D sparse matrix storage in CSR format (`values`, `colIndices`, `rowPtrs`) with dense conversion (`fromDense`, `toDense`), density inspection, sparse matrix-vector product (`spmv`), and sparse-dense matrix product (`spmm`).

## Interface

### Signatures

```pudu
export type CsrMatrix = { rows: Int, cols: Int, values: Array[Float64], colIndices: Array[Int], rowPtrs: Array[Int], dtype: DType } derives Show, Ord, Encode, Decode

export fn fromDense(tensor: &Tensor, tolerance: Float64) -> Result[CsrMatrix, KitError]
export fn toDense(matrix: &CsrMatrix) -> Result[Tensor, KitError]
export fn nnz(matrix: &CsrMatrix) -> Int
export fn density(matrix: &CsrMatrix) -> Float64
export fn spmv(matrix: &CsrMatrix, vector: &Tensor) -> Result[Tensor, KitError]
export fn spmm(matrix: &CsrMatrix, dense: &Tensor) -> Result[Tensor, KitError]
```

### Governance

- Only rank-2 tensors are accepted by `fromDense`.
- `rowPtrs` always has length `rows + 1` with `rowPtrs[0] == 0` and `rowPtrs[rows] == values.length()`.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `test/Kit/TensorTest`.

## Algorithm

- `fromDense` scans row-major, keeping an entry unless `|v| <= tolerance`. A NaN entry is never at most the tolerance, so NaN is stored and the dense round trip returns it. Dropping by a comparison that NaN fails would hide a failed value as a zero.
- `spmv` and `spmm` iterate only over non-zero entries in each row range `rowPtrs[r]..rowPtrs[r+1]`.

## Negative Logic (Prohibited Paths)

- Do not silently accept mismatched inner dimensions in `spmv`/`spmm`; fail with `ShapeMismatch`.

## Depth

DEPTH DEEP. Compact, JSON-serializable sparse representation with exact sparse-dense products.

## Grill Log

- **Q:** Should `fromDense` accept a zero tolerance?
  **A:** Yes; `tolerance >= 0.0` drops values with `|v| <= tolerance` (so `0.0` drops exact zeros). _Rationale:_ supports both exact sparsity and pruned weights. _Rejected:_ hardcoding `0.0`. **RESOLVED**
- **Q:** Should a NaN entry be dropped as a zero when it is converted?
  **A:** No. The drop test is `|v| <= tolerance`, which NaN never satisfies, so NaN is stored and the failure stays visible in the matrix. _Rejected:_ the test `|v| > tolerance` for keeping, which drops NaN silently. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/TensorTest]] · [[test/Kit/OrderingTest]]
