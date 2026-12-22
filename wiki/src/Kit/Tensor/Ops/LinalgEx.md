---
type: module
path: "@root/src/Kit/Tensor/Ops/LinalgEx.pudu"
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgEx.pudu
fidelity: Active
subsystem: "[[Tensor]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, linalg, householder, eigen, histogram, gradient]
aliases: [LinalgEx]
---

# `Kit.Tensor.Ops.LinalgEx`

> `@Kit.Tensor.Ops.LinalgEx`: status-code linear algebra decompositions, Householder QR reflectors, general QR eigendecomposition, block LOBPCG, 2D histograms, and 2D numerical gradients.

## Purpose

Provides non-throwing `*Ex` linear algebra entry points returning `ExResult[T]` with an explicit status code (`info == 0` on success, `1` on failure), along with compact Householder QR (`geqrf`, `orgqr`, `ormqr`), real eigendecomposition by QR steps (`eig`, which reads `Eigen.realSchur`), top-`k` symmetric subspace iteration (`lobpcg`), triangular and chained solvers (`triangularSolve`, `chainMatmul`, `pinverse`), trapezoidal integration (`trapz`), 2D histograms (`histogramdd2d`), and 2D numerical gradients (`gradient2d`).

## Interface

### Exports

- Types: `ExResult[T]`, `GeqrfResult`, `Histogram2dResult`, `Gradient2dResult`
- Status-code wrappers: `choleskyEx`, `invEx`, `solveEx`, `luFactorEx`, `ldlFactorEx`
- Linear algebra & integration: `triangularSolve`, `chainMatmul`, `pinverse`, `trapz`
- Householder QR: `geqrf`, `orgqr`, `ormqr`
- Eigensolvers: `eig`, `lobpcg`
- 2D grid analytics: `histogramdd2d`, `gradient2d`

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Layout.View`, `Kit.Tensor.Ops.Decomp`, `Kit.Tensor.Ops.Eigen`, `Kit.Tensor.Ops.Linalg`, `Kit.Tensor.Ops.LinalgComplete`, `Kit.Tensor.Ops.LinalgExt`, `Kit.Tensor.Ops.NumericExt`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `ExResult` wrappers never swallow invalid arguments into fabricated tensors; failures return `value = None` and `info = 1`.
- `geqrf`, `orgqr`, `ormqr`, `eig`, `lobpcg`, `histogramdd2d`, and `gradient2d` refuse invalid ranks, dimensions, or non-positive iteration/bin counts with `KitError`.
- `eig` refuses a matrix with complex eigenvalues, or one that `maxIter` steps do not triangularize, with `UnsupportedOperation`. It never returns an approximation for such a matrix.
- A NaN setting is refused by the range check `!(tol >= 0.0)`, which is true for NaN, so the call is refused instead of answered.

### Governance

- The norm of the shifted vector reads `Elementary.sqrt`, so an undefined element gives an undefined norm.

## Grill Log

- **Q:** How should `*Ex` functions report failure without throwing?
  **A:** Return `ExResult[T] = { value: Option[T], info: Int }` with `info = 0` and `Some(v)` on success, or `info = 1` and `None` on failure. _Rationale:_ mirrors classic status-code factorization APIs while remaining type-safe via `Option`. **RESOLVED**
- **Q:** Should `ormqr` materialize the full orthogonal matrix `Q`?
  **A:** No; apply the stored Householder reflectors directly from the left or right in forward or reverse order. _Rationale:_ avoids unnecessary `m x m` allocation and preserves orthogonality. **RESOLVED**
- **Q:** Why does `eig` read `Eigen.realSchur` instead of running its own QR loop?
  **A:** One QR loop for real eigenvalues serves `eig`, `eigvals`, and the refusal rule, so they cannot disagree about when a matrix has no real triangular form. _Rationale:_ one tolerance and one refusal. _Rejected:_ a second loop in this module, which returned the diagonal of an unconverged form. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(tol >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(tol >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
