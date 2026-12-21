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

Provides non-throwing `*Ex` linear algebra entry points returning `ExResult[T]` with an explicit status code (`info == 0` on success, `1` on failure), along with compact Householder QR (`geqrf`, `orgqr`, `ormqr`), general square QR eigendecomposition (`eig`), top-`k` symmetric subspace iteration (`lobpcg`), triangular and chained solvers (`triangularSolve`, `chainMatmul`, `pinverse`), trapezoidal integration (`trapz`), 2D histograms (`histogramdd2d`), and 2D numerical gradients (`gradient2d`).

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

## Grill Log

- **Q:** How should `*Ex` functions report failure without throwing?
  **A:** Return `ExResult[T] = { value: Option[T], info: Int }` with `info = 0` and `Some(v)` on success, or `info = 1` and `None` on failure. _Rationale:_ mirrors classic status-code factorization APIs while remaining type-safe via `Option`. **RESOLVED**
- **Q:** Should `ormqr` materialize the full orthogonal matrix `Q`?
  **A:** No; apply the stored Householder reflectors directly from the left or right in forward or reverse order. _Rationale:_ avoids unnecessary `m x m` allocation and preserves orthogonality. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
