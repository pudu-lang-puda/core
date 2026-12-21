---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/LinalgComplete.pudu
---

# `Kit.Tensor.Ops.LinalgComplete`

Symmetric `ldlFactor`/`ldlSolve`, general real QR-iteration `eigvals`, flat `take`/`put`, 2D `indexFill`/`indexPut`, and row-wise `scatterReduce`.

## Exports

- `LdlFactor`
- `ldlFactor`, `ldlSolve`, `eigvals`
- `take`, `put`, `indexFill`, `indexPut`, `scatterReduce`

## Grill Log

- **Q**: Why include `ldlFactor` alongside Cholesky?
  **A**: Handles symmetric indefinite matrices with negative eigenvalues where Cholesky fails.

## Referenced by

- [[src/Kit/Tensor/README]]
