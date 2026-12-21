---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/MatrixOps.pudu
---

# `Kit.Tensor.Ops.MatrixOps`

Fused BLAS-style matrix operations, scaling-and-squaring matrix exponential, Cholesky solvers and inverse, nuclear norm, log-determinant, and lower-triangular vector packing.

## Exports

- `mm`, `mv`, `bmm`, `addmm`, `addmv`, `addr`, `baddbmm`, `inner`
- `matrixExp`, `choleskySolve`, `choleskyInverse`, `nuclearNorm`, `logdet`
- `trilMatrixToVec`, `vecToTrilMatrix`

## Grill Log

- **Q**: How does `matrixExp` maintain accuracy for large-norm matrices?
  **A**: Scales $A$ by $2^{-s}$ until $\|A\|_\infty / 2^s \le 0.5$, evaluates an 18-term Taylor series, and squares $s$ times.

## Referenced by

- [[src/Kit/Tensor/README]]
