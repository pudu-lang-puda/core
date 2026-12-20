---
type: module
path: "@root/src/Kit/Tensor/Ops/Eigen.pudu"
fidelity: Active
subsystem: "[[Tensor]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, eigen, jacobi, linalg]
---

# Eigen (Tensor)

> `@Kit.Tensor.Ops.Eigen`: Symmetric eigendecomposition (`eigh`) via cyclic Jacobi rotations with sorted eigenvalues and orthonormal eigenvectors.

## Grill Log
- **Q:** Why use cyclic Jacobi rotations for `eigh` instead of tridiagonal QR iteration?
  **A:** Jacobi rotations preserve symmetry and orthogonality to machine precision (`~1e-14`) at every sweep, converge quadratically on symmetric matrices, and require no complex shift handling. _Rationale:_ high numerical accuracy and simple, auditable invariant preservation. _Rejected:_ Householder tridiagonalization + implicit QR shifts. **RESOLVED**
- **Q:** Why place `eigh` in its own `Kit.Tensor.Ops.Eigen` module?
  **A:** Keeps `Kit.Tensor.Ops.Decomp` well below the 500-line limit while staying in the same `Ops` dependency tier. _Rationale:_ clean single-responsibility module split. _Rejected:_ growing `Decomp.pudu` past 500 lines. **RESOLVED**

## Referenced by
[[test/Kit/NumericTest]] · [[test/Kit/StressTest]]
