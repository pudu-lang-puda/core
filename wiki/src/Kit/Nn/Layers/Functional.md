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

### Governance

- `cosineSimilarity` reads `Elementary.sqrt`, so an undefined element gives an undefined similarity.

## Grill Log

- **Q**: Why place stateless functional layers in `Kit.Nn.Layers.Functional`?
  **A**: Keeps the `Layers` tier cohesive without introducing circular dependencies with stateful `Module` wrappers.
- **Q**: Why does the `softplus` layer read its scalar from core?
  **A**: The layer scales its input by `beta` and needs `ln(1 + exp(beta x))`. `Kit.Core.Numeric.Elementary.softplus` computes it, and the layer keeps the threshold above which it returns the input. _Rationale:_ one softplus for the activation and for the losses. _Rejected:_ a local logarithm that fell back to the input. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(alpha > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(alpha > 0.0)`, `!(beta > 0.0)`, `!(lambd >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
