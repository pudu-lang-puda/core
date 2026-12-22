---
type: module
path: "@root/src/Kit/Tensor/Sparse/Formats.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, sparse, csc, csr, coo]
aliases: [Formats, Sparse Formats]
---

# Formats

> `@Kit.Tensor.Sparse.Formats`: Compressed Sparse Column (CSC) matrix representation, validated sparse constructors, dense-to-sparse conversions, invariant verification, and index accessors.

## Purpose

Extends the sparse subsystem with `CscMatrix` (`cscFromDense`, `cscToDense`), zero-tolerance dense converters (`toSparseCsc`, `toSparseCsr`, `toSparseCoo`), validated direct constructors (`sparseCooTensor`, `sparseCsrTensor`, `sparseCscTensor`), CSR invariant verification (`checkSparseInvariants`, `isSparseCsr`), and compressed/coordinate index accessors (`crowIndices`, `colIndices`, `rowIndices`, `ccolIndices`).

## Interface

### Signatures

```pudu
export type CscMatrix = { rows: Int, cols: Int, values: Array[Float64], rowIndices: Array[Int], colPtrs: Array[Int], dtype: DType } derives Show, Ord, Encode, Decode

export fn cscFromDense(tensor: &Tensor, tolerance: Float64) -> Result[CscMatrix, KitError]
export fn cscToDense(matrix: &CscMatrix) -> Result[Tensor, KitError]
export fn toSparseCsc(tensor: &Tensor) -> Result[CscMatrix, KitError]
export fn toSparseCsr(tensor: &Tensor) -> Result[CsrMatrix, KitError]
export fn toSparseCoo(tensor: &Tensor) -> Result[CooMatrix, KitError]
export fn sparseCooTensor(rowIndices: &Array[Int], colIndices: &Array[Int], values: &Array[Float64], rows: Int, cols: Int, dtype: DType) -> Result[CooMatrix, KitError]
export fn sparseCsrTensor(crowIdx: &Array[Int], colIdx: &Array[Int], values: &Array[Float64], rows: Int, cols: Int, dtype: DType) -> Result[CsrMatrix, KitError]
export fn sparseCscTensor(ccolIdx: &Array[Int], rowIdx: &Array[Int], values: &Array[Float64], rows: Int, cols: Int, dtype: DType) -> Result[CscMatrix, KitError]
export fn isSparseCsr(matrix: &CsrMatrix) -> Bool
export fn checkSparseInvariants(matrix: &CsrMatrix) -> Result[Bool, KitError]
export fn crowIndices(matrix: &CsrMatrix) -> Array[Int]
export fn colIndices(matrix: &CsrMatrix) -> Array[Int]
export fn rowIndices(matrix: &CscMatrix) -> Array[Int]
export fn ccolIndices(matrix: &CscMatrix) -> Array[Int]
```

### Governance

- Lives in `tensor` tier `Sparse`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.Storage.*`, and `Kit.Tensor.Sparse.*`.
- `CscMatrix` derives `Show, Ord, Encode, Decode` to match `CsrMatrix` and `CooMatrix`.
- All direct sparse constructors validate pointer lengths, monotonicity, start/end offsets, and index bounds before returning a matrix.
- `cscFromDense` and the zero-tolerance converters drop an entry only when its magnitude is at most the tolerance. NaN is never dropped, so NaN is stored and visible in the converted matrix.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Result`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Sparse.Csr`, `Kit.Tensor.Sparse.SparseOps`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Do not accept out-of-bounds row/column indices, non-monotonic pointer arrays, or mismatched value/index lengths in `sparseCooTensor`, `sparseCsrTensor`, `sparseCscTensor`, or `checkSparseInvariants`.

## Depth

DEPTH DEEP. Complete symmetric COO/CSR/CSC format surface with strict structural invariant enforcement.

## Grill Log

- **Q:** Should `sparseCooTensor`, `sparseCsrTensor`, and `sparseCscTensor` round input values onto `dtype`?
  **A:** Yes, via `Tensors.rounded(values, dtype)`. _Rationale:_ matches `Tensor.fromValues` so sparse representations obey the same dtype precision contract as dense tensors. _Rejected:_ storing unrounded `Float64` values under a narrower `dtype`. **RESOLVED**
- **Q:** How should `isSparseCsr` relate to `checkSparseInvariants`?
  **A:** `isSparseCsr` delegates directly to `Result.isOk(&checkSparseInvariants(matrix))`. _Rationale:_ single source of truth for CSR structural invariants with zero duplicated checks. _Rejected:_ maintaining a second boolean validation path. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]]
