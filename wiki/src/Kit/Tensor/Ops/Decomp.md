---
type: module
path: "@root/src/Kit/Tensor/Ops/Decomp.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, linalg, decomposition]
aliases: [Decomp, Matrix Decompositions]
---

# Decomp

> `@Kit.Tensor.Ops.Decomp`: linear algebra decompositions, matrix norms, determinants, linear solvers, and outer products.

## Purpose

Provides core dense linear algebra operations needed across numerical computing, statistics, quantization (Cholesky Hessian inversion), and scientific computing: norms (`L1`, `L2`, `Inf`), trace, outer product, Cholesky decomposition, partial-pivoting LU decomposition, modified Gram-Schmidt QR decomposition, linear system solver, determinant, and matrix inverse.

## Interface

### Signatures

```pudu
export type NormKind = | L1 | L2 | Inf derives Show, Ord, Encode, Decode
export type LuFactor = { l: Tensor, u: Tensor, pivot: Array[Int], sign: Float64 }
export type QrFactor = { q: Tensor, r: Tensor }

export fn trace(matrix: &Tensor) -> Result[Float64, KitError]
export fn norm(tensor: &Tensor, kind: NormKind) -> Result[Float64, KitError]
export fn outer(left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
export fn cholesky(matrix: &Tensor) -> Result[Tensor, KitError]
export fn lu(matrix: &Tensor) -> Result[LuFactor, KitError]
export fn qr(matrix: &Tensor) -> Result[QrFactor, KitError]
export fn solve(matrix: &Tensor, rhs: &Tensor) -> Result[Tensor, KitError]
export fn det(matrix: &Tensor) -> Result[Float64, KitError]
export fn inv(matrix: &Tensor) -> Result[Tensor, KitError]
```

### Governance

- `NormKind` dispatches through a const factory table `NORM_RULES`.
- Non-square matrices are refused with `ShapeMismatch`.
- Non-positive-definite matrices in `cholesky` and singular matrices in `solve`/`inv` are refused with `InvalidArgument`.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `Kit.Quantization`, `test/Kit/TensorTest`.

## Algorithm

- `norm` dispatches via `NORM_RULES` over packed `Std.Lanes` (`Lanes.dot` for L2, `Lanes.abs` + `Lanes.sum` for L1, max absolute value for Inf).
- `cholesky` computes lower-triangular $L$ row-by-row with strict positivity check on each diagonal radicand.
- `lu` performs Doolittle factorization with partial pivoting, recording pivot permutation and parity sign.
- `qr` performs modified Gram-Schmidt orthogonalization.
- `solve` factors via `lu`, applies forward substitution on $L y = P b$, and back substitution on $U x = y$.
- `det` multiplies the diagonal of $U$ by the pivot sign; `inv` solves $A X = I$.

## Negative Logic (Prohibited Paths)

- Do not silently return NaN or zero for singular matrices in `solve`/`inv` or non-SPD matrices in `cholesky`; return `KitError`.
- Do not dispatch `NormKind` through an if-ladder.

## Depth

DEPTH DEEP. Hides pivoting, substitution, and orthogonalization behind single-call functions.

## Grill Log

- **Q:** Should `solve` support both 1D vector RHS `[n]` and 2D matrix RHS `[n, k]`?
  **A:** Yes, handling both avoids separate `solveVec` and `solveMat` APIs and lets `inv` reuse `solve` directly. _Rationale:_ minimal surface, maximum leverage. _Rejected:_ vector-only solver. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/TensorTest]]
