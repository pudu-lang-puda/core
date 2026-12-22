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

> `@Kit.Tensor.Ops.Eigen`: Symmetric eigendecomposition (`eigh`) via cyclic Jacobi rotations and thin Singular Value Decomposition (`svd`) via one-sided Jacobi rotations on the columns.

## Governance

- `eigh` works on the matrix scaled by [[src/Kit/Tensor/Ops/Scale]] `binaryScale`. Its convergence tolerance is relative to the Frobenius norm of the scaled matrix.
- `eigh` fails with `ResourceExhausted` when its sweeps end without convergence. It never returns the eigenvalues of an unconverged matrix.
- `eigh` and `svd` refuse a matrix holding NaN or infinity with `InvalidArgument`.
- `svd` does not use the eigenvalues of `A^T A`. Columns of `u` for negligible singular values are completed to an orthonormal set.

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Scale]].

## Algorithm

- `eigh` applies cyclic Jacobi sweeps to the scaled matrix until the off-diagonal mass is at most the relative tolerance, then unscales the eigenvalues exactly.
- `svd` applies one-sided Jacobi rotations to pairs of columns of `A`, which orthogonalizes the columns in place. The column norms are the singular values, and the normalized columns form `u`. Each rotation acts on `A` directly, so a small singular value keeps its relative accuracy. Squaring the matrix would lose singular values below about 1e-8 of the largest, because the eigenvalues of `A^T A` carry only the precision of its largest entry.
- Columns of `u` for zero or negligible singular values are completed with Modified Gram-Schmidt against the columns already fixed, giving an orthonormal set.

## Grill Log
- **Q:** Why use cyclic Jacobi rotations for `eigh` instead of tridiagonal QR iteration?
  **A:** Jacobi rotations preserve symmetry and orthogonality to machine precision (`~1e-14`) at every sweep, converge quadratically on symmetric matrices, and require no complex shift handling. _Rationale:_ high numerical accuracy and simple, auditable invariant preservation. _Rejected:_ Householder tridiagonalization + implicit QR shifts. **RESOLVED**
- **Q:** How does `svd` compute `A = U * diag(s) * V^T`?
  **A:** Applies one-sided Jacobi rotations to the columns of `A` until every pair is orthogonal. The column norms are `s`, the normalized columns are `u`, and the accumulated rotations are `v`. Modified Gram-Schmidt completes `u` for negligible singular values. _Rationale:_ squaring the matrix loses singular values below about 1e-8 of the largest, and this method never squares it. _Rejected:_ the eigenvalues of `A^T A`, which lose those values. **RESOLVED**
- **Q:** Why does a failed `eigh` return an error and not its current eigenvalues?
  **A:** An unconverged sweep has off-diagonal mass left, so its diagonal is not an eigenvalue estimate a caller can trust. The error kind is `ResourceExhausted`, because the sweep budget is the exhausted resource and the error enum has no numeric-failure kind. _Rationale:_ a visible failure instead of a silent approximation. _Rejected:_ returning the partial diagonal. **RESOLVED**

## Referenced by
[[test/Kit/NumericTest]] · [[test/Kit/StressTest]] · [[test/Kit/EdgeCasesStressTest]] · [[test/Kit/FactorTest]] · [[src/Kit/Tensor/Ops/Scale]]
