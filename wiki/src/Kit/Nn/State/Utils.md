---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Utils.pudu
---

# `Kit.Nn.State.Utils`

Parameter flattening/unflattening (`parametersToVector`, `vectorToParameters`), variable-length sequence padding (`padSequence`, `unpadSequence`), `weightNorm`, global gradient norm & clipping (`getTotalNorm`, `clipGradNorm`), `orthogonal` parametrization, `randomStructured` pruning, and 4D `fuseConvBnWeights`.

## Grill Log

- **Q**: Why place `padSequence` and `parametersToVector` in `Kit.Nn.State.Utils`?
  **A**: Keeps parameter and batch-shaping helpers independent of stateful `Module` layers inside the `State` tier.

## Referenced by

- [[src/Kit/Nn/README]]
