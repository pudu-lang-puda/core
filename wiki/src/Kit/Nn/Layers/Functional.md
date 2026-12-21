---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/Functional.pudu
---

# `Kit.Nn.Layers.Functional`

Stateless functional neural-network activations and spatial operators over `Kit.Tensor`.

## Exports

- `elu`, `celu`, `selu`, `leakyRelu`, `relu6`, `hardtanh`
- `hardsigmoid`, `hardswish`, `softplus`, `mish`, `logsigmoid`, `softsign`
- `hardshrink`, `softshrink`, `tanhshrink`, `glu`, `softmin`
- `oneHot`, `cosineSimilarity`

## Grill Log

- **Q**: Why place stateless functional layers in `Kit.Nn.Layers.Functional`?
  **A**: Keeps the `Layers` tier cohesive without introducing circular dependencies with stateful `Module` wrappers.

## Referenced by

- [[src/Kit/Nn/README]]
