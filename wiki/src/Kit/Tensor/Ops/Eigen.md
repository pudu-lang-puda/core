---
type: module
path: "@root/src/Kit/Tensor/Ops/Eigen.pudu"
fidelity: Active
subsystem: "[[Tensor]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, eigen, svd, jacobi, linalg]
---

# Eigen (Tensor)

> `@Kit.Tensor.Ops.Eigen`: Symmetric eigendecomposition (`eigh`) via cyclic Jacobi rotations, real eigenvalues (`realSchur`) by QR steps, and thin Singular Value Decomposition (`svd`) via one-sided Jacobi rotations on the columns.

## Governance

- `eigh` works on the matrix scaled by [[src/Kit/Tensor/Ops/Scale]] `binaryScale`. Its convergence tolerance is relative to the Frobenius norm of the scaled matrix.
- `eigh` fails with `ResourceExhausted` when its sweeps end without convergence. It never returns the eigenvalues of an unconverged matrix.
- `eigh` and `svd` refuse a matrix holding NaN or infinity with `InvalidArgument`.
- `svd` does not use the eigenvalues of `A^T A`. Columns of `u` for negligible singular values are completed to an orthonormal set.
- `svd` accepts a wide matrix as well as a tall one. It returns `k = min(m, n)` singular values, with `u` of shape `[m, k]` and `vt` of shape `[k, n]`.
- The records are `EigenFactor` (`values`, `vectors`) and `SvdFactor` (`u`, `s`, `vt`).
- `realSchur` returns the real eigenvalues of a square matrix, with the orthogonal basis of its triangular form. A symmetric matrix goes to `eigh`. A matrix with complex eigenvalues, or one whose triangular form `maxIter` steps do not reach, is refused with `UnsupportedOperation`.

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Scale]], [[src/Kit/Tensor/Ops/Order]], [[src/Kit/Tensor/Ops/Decomp]], [[src/Kit/Tensor/Ops/Linalg]], the `Kit.Tensor.Layout.View` and `Kit.Core.Types.DType` modules.

## Algorithm

- `eigh` applies cyclic Jacobi sweeps to the scaled matrix until the off-diagonal mass is at most the relative tolerance, then unscales the eigenvalues exactly.
- `svd` applies one-sided Jacobi rotations to pairs of columns of `A`, which orthogonalizes the columns in place. The column norms are the singular values, and the normalized columns form `u`. Each rotation acts on `A` directly, so a small singular value keeps its relative accuracy. Squaring the matrix would lose singular values below about 1e-8 of the largest, because the eigenvalues of `A^T A` carry only the precision of its largest entry.
- Columns of `u` for zero or negligible singular values are completed with Modified Gram-Schmidt against the columns already fixed, giving an orthonormal set.
- `svd` of a wide matrix factors its transpose and exchanges `u` and `vt` of the result, so the same column rotations serve both shapes.
- `realSchur` runs QR steps `A <- R Q` and accumulates the orthogonal factors into the basis. A symmetric matrix goes to `eigh` before any step. After `maxIter` steps the diagonal holds the eigenvalues when every entry below the diagonal is at most `1e-9` times the largest entry in magnitude. Otherwise the call is refused. A complex pair never leaves a triangle, so this test catches it.

### Governance

- Vector lengths read `Elementary.sqrt`, so an undefined element gives an undefined length.

## Grill Log
- **Q:** Why use cyclic Jacobi rotations for `eigh` instead of tridiagonal QR iteration?
  **A:** Jacobi rotations preserve symmetry and orthogonality to machine precision (`~1e-14`) at every sweep, converge quadratically on symmetric matrices, and require no complex shift handling. _Rationale:_ high numerical accuracy and simple, auditable invariant preservation. _Rejected:_ Householder tridiagonalization + implicit QR shifts. **RESOLVED**
- **Q:** How does `svd` compute `A = U * diag(s) * V^T`?
  **A:** Applies one-sided Jacobi rotations to the columns of `A` until every pair is orthogonal. The column norms are `s`, the normalized columns are `u`, and the accumulated rotations are `v`. Modified Gram-Schmidt completes `u` for negligible singular values. _Rationale:_ squaring the matrix loses singular values below about 1e-8 of the largest, and this method never squares it. _Rejected:_ the eigenvalues of `A^T A`, which lose those values. **RESOLVED**
- **Q:** Why does a failed `eigh` return an error and not its current eigenvalues?
  **A:** An unconverged sweep has off-diagonal mass left, so its diagonal is not an eigenvalue estimate a caller can trust. The error kind is `ResourceExhausted`, because the sweep budget is the exhausted resource and the error enum has no numeric-failure kind. _Rationale:_ a visible failure instead of a silent approximation. _Rejected:_ returning the partial diagonal. **RESOLVED**
- **Q:** Why does `svd` transpose a wide matrix instead of running the rotations on it?
  **A:** The rotations orthogonalize the columns of a matrix with at least as many rows as columns. Factoring the transpose of a wide matrix gives that shape, and exchanging `u` and `vt` restores `A = U * diag(s) * V^T`. _Rationale:_ one rotation scheme serves both shapes. _Rejected:_ a second scheme for wide input. **RESOLVED**
- **Q:** Why does `realSchur` refuse a matrix whose QR steps leave entries below the diagonal?
  **A:** Such a matrix has not reached triangular form, so its diagonal is not the list of eigenvalues. Complex eigenvalues never reach a triangle, so a matrix with them is refused too. The tolerance is `1e-9` relative to the largest entry. _Rationale:_ a visible refusal instead of a wrong list of values. _Rejected:_ returning the diagonal of an unconverged form. **RESOLVED**
- **Q:** Why does a symmetric matrix go to `eigh` inside `realSchur`?
  **A:** `eigh` returns orthogonal eigenvectors with its own convergence test, so the QR steps are not needed for a symmetric matrix. _Rationale:_ one tested method for the symmetric case. _Rejected:_ QR steps for symmetric input. **RESOLVED**

## Referenced by
[[test/Kit/NumericTest]] · [[test/Kit/StressTest]] · [[test/Kit/EdgeCasesStressTest]] · [[test/Kit/FactorTest]] · [[test/Kit/LinearReferenceTest]] · [[src/Kit/Tensor/Ops/LinalgEx]] · [[src/Kit/Tensor/Ops/LinalgComplete]] · [[src/Kit/Tensor/Ops/Scale]]
