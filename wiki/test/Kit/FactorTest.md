---
type: test
path: "@root/test/Kit/FactorTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, tensor, decomposition, qr, svd, eigh]
---

# FactorTest

> `@Test.Kit.FactorTest`: matrix factors stay orthonormal and accurate for deficient and badly scaled input, and undefined input or missing convergence is refused.

## Contract

The suite runs three fact groups, each checked by a `Rules` schema: `factors`, `values`, and `refused`. Accuracy is judged against the largest element of the input, with a bound of `1e-13`.

- **Success, factors:** for full-rank, repeated-column, zero, rank-one, tiny (entries near `1e-20`), huge (entries near `1e20`), and nearly dependent matrices, the columns of `q` from `Decomp.qr` are orthonormal, `q r` rebuilds the input, and `r` has a non-negative diagonal with zeros below it. The columns of `u` and `v` from `Eigen.svd` are orthonormal, and `u diag(s) vt` rebuilds the input.
- **Success, values:** the singular values of `[1, 1; 1e-9, 0; 0, 1e-9]` include `1e-9` within `1e-15`, a value that squaring the matrix would lose. The eigenvalues of the tiny symmetric matrix `[2e-20, 1e-20; 1e-20, 2e-20]` are `1e-20` and `3e-20` within `1e-33`. `FinalExt.lobpcgTop1` of `diag(1, -4)` gives `-4` within `1e-10`.
- **Failure, refusals:** `eigh`, `svd`, and `qr` each refuse a matrix holding NaN. `FinalExt.lobpcgTop1` of `diag(5, -5)` is refused, because equal-size eigenvalues of opposite sign leave the power iteration without a limit, and the iteration ends with a non-convergence error.

## Grill Log

- **Q:** Why check orthonormality of `q` directly and not only that `q r` rebuilds the input?
  **A:** A factor can rebuild the input while its columns drift apart, which Gram-Schmidt does on nearly dependent columns. The orthonormality check catches that loss separately. **RESOLVED**
- **Q:** Why include a nearly dependent matrix and a value near `1e-9`?
  **A:** Those are the inputs where a squared-matrix method loses small singular values and where a pivot test can accept a deficient column by accident. They keep the Jacobi and Householder paths honest. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Decomp]], [[src/Kit/Tensor/Ops/Eigen]], [[src/Kit/Tensor/Ops/FinalExt]], [[src/Kit/Tensor/Ops/Linalg]], [[src/Kit/Tensor/Layout/View]], [[src/Kit/Tensor/Ops/Scale]], [[src/Kit/Core/Validation/Rules]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Scale]]
