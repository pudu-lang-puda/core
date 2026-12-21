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

## Referenced by

- [[src/Kit/Tensor/README]]
