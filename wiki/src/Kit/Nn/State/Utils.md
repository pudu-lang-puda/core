---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Utils.pudu
---

# `Kit.Nn.State.Utils`

Parameter flattening/unflattening (`parametersToVector`, `vectorToParameters`), variable-length sequence padding (`padSequence`, `unpadSequence`), `weightNorm`, global gradient norm & clipping (`getTotalNorm`, `clipGradNorm`), `orthogonal` parametrization, `randomStructured` pruning of exactly the asked count of rows through `Pruning`, and 4D `fuseConvBnWeights`, which goes through `Pruning.foldNorm`.

## Governance

- `getTotalNorm` finds the largest magnitude first and computes the norm of the gradients divided by it, so finite gradients never overflow. It answers infinity or NaN when an element is infinite or NaN, and refuses a NaN `p`.
- `clipGradNorm` refuses a norm that is not finite with `InvalidArgument`, because scaling by it would turn every gradient into zero or NaN.
- `randomStructured` fixes the number of pruned rows by `Pruning.pruneCount` on the amount, not by the draws, and refuses a matrix that is not rank 2.
- `fuseConvBnWeights` refuses a kernel that is not rank 4, then calls `Pruning.foldNorm`, so its statistics checks are the same as for a Linear fusion.

### Governance

- Norms read `Elementary.sqrt` and `Elementary.power`, so an undefined gradient gives an undefined norm.

## Grill Log

- **Q**: Why place `padSequence` and `parametersToVector` in `Kit.Nn.State.Utils`?
  **A**: Keeps parameter and batch-shaping helpers independent of stateful `Module` layers inside the `State` tier.

## Linkage

- **Requires:** [[src/Kit/Nn/State/Pruning]], [[src/Kit/Tensor/Ops/Decomp]].

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/TrainingSemanticsTest]]
- [[test/Kit/ModuleSurfaceTest]]
