---
type: module
unit: tensor
tier: Compose
source: src/Kit/Tensor/Compose/ShapeOps.pudu
---

# `Kit.Tensor.Compose.ShapeOps`

Tensor splitting, column/row stacking, multi-tensor broadcast alignment, `diagflat`, `tile`, `ravel`, and seeded discrete random sampling (`randperm`, `randint`, `multinomial`).

## Exports

- `columnStack`, `rowStack`, `tensorSplit`, `hsplit`, `vsplit`, `dsplit`
- `broadcastTensors`, `diagflat`, `tile`, `ravel`
- `randperm`, `randint`, `multinomial`

## Grill Log

- **Q**: How does `multinomial` handle sampling without replacement?
  **A**: Zeroes out the selected category's weight after each draw and renormalizes the remaining total, refusing `numSamples > weights.length`.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(v >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(v >= 0.0)`, `!(total > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
