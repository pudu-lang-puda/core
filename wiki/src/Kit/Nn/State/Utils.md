---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Utils.pudu
---

# `Kit.Nn.State.Utils`

Parameter flattening/unflattening (`parametersToVector`, `vectorToParameters`), variable-length sequence padding (`padSequence`, `unpadSequence`), `weightNorm`, global gradient norm & clipping (`getTotalNorm`, `clipGradNorm`), `orthogonal` parametrization, `randomStructured` pruning, and 4D `fuseConvBnWeights`.

## Governance

- `getTotalNorm` finds the largest magnitude first and computes the norm of the gradients divided by it, so finite gradients never overflow. It answers infinity or NaN when an element is infinite or NaN, and refuses a NaN `p`.
- `clipGradNorm` refuses a norm that is not finite with `InvalidArgument`, because scaling by it would turn every gradient into zero or NaN.

## Grill Log

- **Q**: Why place `padSequence` and `parametersToVector` in `Kit.Nn.State.Utils`?
  **A**: Keeps parameter and batch-shaping helpers independent of stateful `Module` layers inside the `State` tier.

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/TrainingSemanticsTest]]
