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

Provides core dense linear algebra operations needed across numerical computing, statistics, quantization (Cholesky Hessian inversion), and scientific computing: norms (`L1`, `L2`, `Inf`), trace, outer product, Cholesky decomposition, partial-pivoting LU decomposition, Householder QR decomposition on the scaled matrix, linear system solver, determinant, and matrix inverse.

## Interface

### Signatures

```pudu
export type NormKind = | L1 | L2 | Inf derives Show, Ord, Encode, Decode
export type LuFactor = { l: Tensor, u: Tensor, pivot: Array[Int], sign: Float64 }
export type QrFactor = { q: Tensor, r: Tensor }

export fn trace(matrix: &Tensor) -> Fallible[Float64]
export fn norm(tensor: &Tensor, kind: NormKind) -> Fallible[Float64]
export fn outer(left: &Tensor, right: &Tensor) -> Fallible[Tensor]
export fn cholesky(matrix: &Tensor) -> Fallible[Tensor]
export fn lu(matrix: &Tensor) -> Fallible[LuFactor]
export fn qr(matrix: &Tensor) -> Fallible[QrFactor]
export fn solve(matrix: &Tensor, rhs: &Tensor) -> Fallible[Tensor]
export fn det(matrix: &Tensor) -> Fallible[Float64]
export fn inv(matrix: &Tensor) -> Fallible[Tensor]
```

### Governance

- `NormKind` dispatches through a const factory table `NORM_RULES`.
- Non-square matrices are refused with `ShapeMismatch`.
- Non-positive-definite matrices in `cholesky` and singular matrices in `solve`/`inv` are refused with `InvalidArgument`.
- `qr` refuses a matrix holding NaN or infinity with `InvalidArgument`, through [[src/Kit/Tensor/Ops/Scale]] `binaryScale`.
- `qr` returns a `q` whose columns are orthonormal even for rank-deficient input, and an `r` with a non-negative diagonal.

- Norms read `Elementary.sqrt`, and the infinity norm reads `Elementary.larger`, so an undefined element gives an undefined norm.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`, [[src/Kit/Tensor/Ops/Scale]].
- **Consumed by:** `Kit.Quantization`, `test/Kit/TensorTest`.

## Algorithm

- `norm` dispatches via `NORM_RULES` over packed `Std.Lanes` (`Lanes.dot` for L2, `Lanes.abs` + `Lanes.sum` for L1, max absolute value for Inf).
- `cholesky` computes lower-triangular $L$ row-by-row with strict positivity check on each diagonal radicand.
- `lu` performs Doolittle factorization with partial pivoting, recording pivot permutation and parity sign.
- `qr` scales the matrix by [[src/Kit/Tensor/Ops/Scale]] `binaryScale`, then applies Householder reflections. The reflections keep `q` orthonormal where Gram-Schmidt loses orthogonality on nearly dependent columns. The diagonal of `r` is made non-negative by the sign of each reflection, and the scale is undone exactly on `r`.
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
- **Q:** Why Householder reflections for `qr` instead of Gram-Schmidt?
  **A:** Gram-Schmidt loses orthogonality when columns are nearly dependent, so `q` drifts from orthonormal exactly where a caller needs it. Householder reflections stay orthonormal for deficient input, and the scale keeps the entries in range. _Rationale:_ `q` is orthonormal for every input that is accepted. _Rejected:_ modified Gram-Schmidt, which is cheaper and loses that guarantee. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/TensorTest]] · [[test/Kit/FactorTest]]
