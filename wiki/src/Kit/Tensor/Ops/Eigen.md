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

> `@Kit.Tensor.Ops.Eigen`: Symmetric eigendecomposition (`eigh`) via cyclic Jacobi rotations and thin Singular Value Decomposition (`svd`).

## Grill Log
- **Q:** Why use cyclic Jacobi rotations for `eigh` instead of tridiagonal QR iteration?
  **A:** Jacobi rotations preserve symmetry and orthogonality to machine precision (`~1e-14`) at every sweep, converge quadratically on symmetric matrices, and require no complex shift handling. _Rationale:_ high numerical accuracy and simple, auditable invariant preservation. _Rejected:_ Householder tridiagonalization + implicit QR shifts. **RESOLVED**
- **Q:** How does `svd` compute `A = U * diag(s) * V^T`?
  **A:** Computes the symmetric Gram matrix `G = A^T A` (for `m >= n`), calls `eigh(&G)`, reverses eigenvalues/eigenvectors into descending singular value order `s_i = sqrt(max(lambda_i, 0))`, and recovers `U_i = (A * V_i) / s_i` with Modified Gram-Schmidt completion for any zero singular values. _Rationale:_ reuses the high-precision Jacobi eigensolver cleanly inside the `Ops` tier. _Rejected:_ duplicating a separate bidiagonal QR driver. **RESOLVED**

## Referenced by
[[test/Kit/NumericTest]] · [[test/Kit/StressTest]] · [[test/Kit/EdgeCasesStressTest]]
