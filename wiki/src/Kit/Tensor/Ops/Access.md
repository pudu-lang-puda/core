---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Access.pudu
---

# `Kit.Tensor.Ops.Access`

Tensor access and metric helpers: `maskedScatter`, `expandAs`, `invertPermutation`, `broadcastShapes`, `dot`, `ger`, `dist`, `cov`, and `corrcoef`.

### Governance

- Norms read `Elementary.sqrt` and `Elementary.power`, and standard deviations read `Elementary.sqrt`, so an undefined element gives an undefined norm or deviation.

## Grill Log

- **Q**: Why delegate `cov` and `corrcoef` to `Kit.Tensor.Ops.Stats`?
  **A**: Keeps statistical implementations single-sourced while providing the standard concise entry points.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p >= 1.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p >= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
