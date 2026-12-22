---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/GradClipExt.pudu
---

# `Kit.Nn.Layers.GradClipExt`

Global unstructured L1 magnitude pruning (`globalUnstructured`), whose count comes from `Pruning.pruneCount`, element-wise gradient value clipping (`clipGradValue`), and precomputed-norm gradient scaling (`clipGradsWithNorm`).

## Exports

- `globalUnstructured`, `clipGradValue`, `clipGradsWithNorm`

## Governance

- `globalUnstructured` turns `amount` into a count of parameters through `Pruning.pruneCount`. It prunes the smallest magnitudes up to that count, so ties at the threshold are pruned only until the count is reached. It refuses an amount that is not finite or lies outside `[0.0, 1.0]` with `InvalidArgument`.

## Grill Log

- **Q**: Why split `GradClipExt` from `FunctionalFinal`?
  **A**: Keeps both modules comfortably under the 500-line ceiling while isolating parameter pruning and gradient clipping utilities.

## Linkage

- **Requires:** [[src/Kit/Nn/State/Pruning]].

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/ModuleSurfaceTest]]
