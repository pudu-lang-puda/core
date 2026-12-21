---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Pruning.pudu
---

# `Kit.Nn.State.Pruning`

Unstructured magnitude/random pruning, structured row-wise $L_p$ pruning, custom mask application, and Linear+BatchNorm inference weight fusion.

## Exports

- `PrunedResult`, `FusedWeights`
- `customFromMask`, `l1Unstructured`, `randomUnstructured`, `lnStructured`
- `fuseLinearBnWeights`

## Grill Log

- **Q**: Why place pruning and BN weight fusion in the `State` tier?
  **A**: Both operate directly on parameter tensors without depending on layer forward passes or autograd tapes.

## Referenced by

- [[src/Kit/Nn/README]]
