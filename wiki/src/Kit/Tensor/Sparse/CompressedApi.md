---
type: module
path: "@root/src/Kit/Tensor/Sparse/CompressedApi.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, sparse, compressed, gradcheck]
aliases: [CompressedApi, Compressed Sparse API]
---

# CompressedApi

> `@Kit.Tensor.Sparse.CompressedApi`: Unified compressed sparse layout descriptor, validated compressed sparse tensor constructor for CSR/CSC/BSR/BSC layouts, and sparse-support finite-difference gradient verification.

## Purpose

Exposes the unified compressed sparse tensor API (`CompressedLayout`, `sparseCompressedTensor`) covering CSR (`CrowCol`), CSC (`CcolRow`), BSR (`BlockRow`), and BSC (`BlockCol`) layouts through a single `const` layout specification table, along with `asSparseGradcheck` for central finite-difference gradient verification over the non-zero support of a CSR matrix.

## Interface

### Signatures

```pudu
export type CompressedLayout =
  | CrowCol
  | CcolRow
  | BlockRow
  | BlockCol
derives Show, Ord, Encode, Decode

export fn sparseCompressedTensor(
  layout: CompressedLayout,
  compressedIndices: &Array[Int],
  plainIndices: &Array[Int],
  values: &Array[Float64],
  rows: Int,
  cols: Int,
  blockR: Int,
  blockC: Int,
  dtype: DType
) -> Result[Tensor, KitError]

export fn asSparseGradcheck(
  f: TryProjection[Tensor, Tensor, KitError],
  sparseInput: &CsrMatrix,
  analyticGrad: &Tensor,
  eps: Float64,
  atol: Float64,
  rtol: Float64
) -> Result[Bool, KitError]
```

### Governance

- Lives in `tensor` tier `Sparse`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.Storage.*`, and `Kit.Tensor.Sparse.*`.
- `CompressedLayout` dispatches exclusively through a module-level `const LAYOUT_SPECS: Map[CompressedLayout, LayoutSpec]` table with zero per-call match chains.
- `asSparseGradcheck` accepts a named callback alias (`TryProjection[Tensor, Tensor, KitError]`) from `Kit.Core.Functions.Callback`.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Tensor.Sparse.Csr`, `Kit.Tensor.Sparse.Formats`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Never silently accept non-monotonic compressed pointers, out-of-bounds plain indices, mismatched value buffer lengths, or block dimensions that do not evenly divide `(rows, cols)`.
- Never accept non-positive or non-finite `eps`, or negative/non-finite `atol`/`rtol` in `asSparseGradcheck`.

## Depth

DEPTH DEEP. Unified four-layout compressed sparse validation and materialization plus sparse-support numerical gradient verification.

## Grill Log

- **Q:** How should `sparseCompressedTensor` avoid duplicating validation and materialization logic across CSR, CSC, BSR, and BSC?
  **A:** Map each `CompressedLayout` variant through `const LAYOUT_SPECS` to `{ rowCompressed: Bool, blocked: Bool }`, normalize unblocked layouts to `1x1` blocks, validate pointer/index/value invariants once, and scatter each stored block into the dense `[rows, cols]` result tensor. _Rationale:_ enforces the `const` factory table rule and guarantees identical invariant checking across all four compressed layouts. _Rejected:_ four separate match arms re-implementing pointer validation. **RESOLVED**
- **Q:** How should `asSparseGradcheck` evaluate numerical gradients for a sparse CSR input?
  **A:** Validate the CSR invariants, materialize the dense matrix, and compute central finite differences of `sum(f(x))` strictly at each stored non-zero coordinate `(r, c)`, checking `|num - ana| <= atol + rtol * |ana|`. _Rationale:_ verifies sparse-preserving gradients in `O(nnz)` evaluations rather than `O(rows * cols)`. _Rejected:_ perturbing structural zeros outside the sparse support. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
