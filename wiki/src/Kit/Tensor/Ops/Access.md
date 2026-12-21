---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Access.pudu
---

# `Kit.Tensor.Ops.Access`

Tensor access and metric helpers: `maskedScatter`, `expandAs`, `invertPermutation`, `broadcastShapes`, `dot`, `ger`, `dist`, `cov`, and `corrcoef`.

## Grill Log

- **Q**: Why delegate `cov` and `corrcoef` to `Kit.Tensor.Ops.Stats`?
  **A**: Keeps statistical implementations single-sourced while providing the standard concise entry points.

## Referenced by

- [[src/Kit/Tensor/README]]
