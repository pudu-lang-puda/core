---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/GradClipExt.pudu
---

# `Kit.Nn.Layers.GradClipExt`

Global unstructured L1 magnitude pruning (`globalUnstructured`), element-wise gradient value clipping (`clipGradValue`), and precomputed-norm gradient scaling (`clipGradsWithNorm`).

## Exports

- `globalUnstructured`, `clipGradValue`, `clipGradsWithNorm`

## Grill Log

- **Q**: Why split `GradClipExt` from `FunctionalFinal`?
  **A**: Keeps both modules comfortably under the 500-line ceiling while isolating parameter pruning and gradient clipping utilities.

## Referenced by

- [[src/Kit/Nn/README]]
