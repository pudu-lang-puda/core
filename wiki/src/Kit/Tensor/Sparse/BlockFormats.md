---
type: module
path: "@root/src/Kit/Tensor/Sparse/BlockFormats.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, sparse, bsr, bsc, csr, coo]
aliases: [BlockFormats, Block Sparse Formats]
---

# BlockFormats

> `@Kit.Tensor.Sparse.BlockFormats`: Block Sparse Row (`BsrMatrix`) and Block Sparse Column (`BscMatrix`) formats, sparse inspection predicates, hybrid sparse-dense products, and sparse-dense `addmm`.

## Purpose

Completes the sparse matrix surface with block-compressed formats (`BsrMatrix`, `BscMatrix`), dense-to-block-sparse constructors (`sparseBsrTensor`, `sparseBscTensor`, `toSparseBsr`, `toSparseBsc`), COO conversion (`toSparse`), structural predicates (`isSparse`, `isCoalesced`, `denseDim`, `sparseDim`, `checkSparseTensorInvariants`), sparse-dense products (`smm`, `dsmm`, `hsmm`, `hspmm`), and scaled sparse-dense multiply-add (`saddmm`, `sspaddmm`).

## Interface

### Signatures

```pudu
export type BsrMatrix = { rows: Int, cols: Int, blockR: Int, blockC: Int, crowIndices: Array[Int], colIndices: Array[Int], values: Array[Float64], dtype: DType } derives Show, Ord, Encode, Decode
export type BscMatrix = { rows: Int, cols: Int, blockR: Int, blockC: Int, ccolIndices: Array[Int], rowIndices: Array[Int], values: Array[Float64], dtype: DType } derives Show, Ord, Encode, Decode

export fn sparseBsrTensor(dense: &Tensor, blockR: Int, blockC: Int) -> Result[BsrMatrix, KitError]
export fn sparseBscTensor(dense: &Tensor, blockR: Int, blockC: Int) -> Result[BscMatrix, KitError]
export fn toSparseBsr(dense: &Tensor, blockR: Int, blockC: Int) -> Result[BsrMatrix, KitError]
export fn toSparseBsc(dense: &Tensor, blockR: Int, blockC: Int) -> Result[BscMatrix, KitError]
export fn toSparse(dense: &Tensor) -> Result[CooMatrix, KitError]
export fn isSparse(csr: &CsrMatrix) -> Bool
export fn isCoalesced(coo: &CooMatrix) -> Bool
export fn denseDim(csr: &CsrMatrix) -> Int
export fn sparseDim(csr: &CsrMatrix) -> Int
export fn smm(a: &CsrMatrix, b: &Tensor) -> Result[Tensor, KitError]
export fn dsmm(a: &CsrMatrix, b: &Tensor) -> Result[Tensor, KitError]
export fn hsmm(a: &CsrMatrix, b: &Tensor) -> Result[CsrMatrix, KitError]
export fn hspmm(a: &CsrMatrix, b: &Tensor) -> Result[CsrMatrix, KitError]
export fn saddmm(input: &Tensor, a: &CsrMatrix, b: &Tensor, beta: Float64, alpha: Float64) -> Result[Tensor, KitError]
export fn sspaddmm(input: &CsrMatrix, a: &CsrMatrix, b: &Tensor, beta: Float64, alpha: Float64) -> Result[CsrMatrix, KitError]
export fn checkSparseTensorInvariants(csr: &CsrMatrix) -> Result[Bool, KitError]
```

### Governance

- Lives in `tensor` tier `Sparse`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.Storage.*`, and `Kit.Tensor.Sparse.*`.
- `BsrMatrix` and `BscMatrix` derive `Show, Ord, Encode, Decode` to match `CsrMatrix`, `CscMatrix`, and `CooMatrix`.
- Block constructors validate positive block extents and exact divisibility of matrix dimensions before scanning blocks.
- An entry is dropped only when its magnitude is at most the tolerance, so NaN is stored. A block is kept when any of its entries is kept, so a block holding NaN is never dropped.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Sparse.Csr`, `Kit.Tensor.Sparse.Formats`, `Kit.Tensor.Sparse.SparseOps`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Do not silently pad or truncate dense matrices whose row or column counts are not divisible by `blockR` or `blockC`.
- Do not accept non-finite `alpha` or `beta` scalars in `saddmm` or `sspaddmm`.

## Depth

DEPTH DEEP. Full block-sparse construction, COO coalescing inspection, and sparse-dense linear algebra facades.

## Grill Log

- **Q:** How should `BsrMatrix` and `BscMatrix` store block payloads?
  **A:** Flattened row-major `values: Array[Float64]` of length `numBlocks * blockR * blockC` alongside compressed block pointers and block indices. _Rationale:_ preserves `derives Show, Ord, Encode, Decode` with flat contiguous arrays matching `CsrMatrix` and `CscMatrix`. _Rejected:_ nested `Array[Array[Float64]]` per block. **RESOLVED**
- **Q:** What constitutes a coalesced `CooMatrix` in `isCoalesced`?
  **A:** Valid non-negative dimensions, matching index/value lengths, in-bounds coordinates, and strictly increasing lexicographical `(row, col)` order with no duplicate pairs. _Rationale:_ matches the invariant produced by `SparseOps.coalesce`. _Rejected:_ checking only for duplicates without verifying ordering. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
