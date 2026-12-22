---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgComplete.pudu
---

# `Kit.Tensor.Ops.LinalgComplete`

Symmetric `ldlFactor`/`ldlSolve`, real eigenvalues `eigvals` (read from `Eigen.realSchur`), flat `take`/`put`, 2D `indexFill`/`indexPut`, and row-wise `scatterReduce`.

## Exports

- `LdlFactor`
- `ldlFactor`, `ldlSolve`, `eigvals`
- `take`, `put`, `indexFill`, `indexPut`, `scatterReduce`

## Grill Log

- **Q**: Why include `ldlFactor` alongside Cholesky?
  **A**: Handles symmetric indefinite matrices with negative eigenvalues where Cholesky fails.
- **Q**: Why does `eigvals` refuse instead of returning the diagonal of an unconverged form?
  **A**: A QR step that leaves an entry below the diagonal has not reached triangular form, so its diagonal is not the list of eigenvalues. `Eigen.realSchur` refuses with `UnsupportedOperation` in that case, and complex eigenvalues never reach a triangle, so they are refused too. _Rationale:_ a visible refusal instead of a wrong list of values. _Rejected:_ the diagonal of an unconverged form. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/LinearReferenceTest]]
