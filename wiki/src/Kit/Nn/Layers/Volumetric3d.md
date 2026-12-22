---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/Volumetric3d.pudu
---

# `Kit.Nn.Layers.Volumetric3d`

Volumetric 5D NCDHW layers (`adaptiveAvgPool3d`, `adaptiveMaxPool3d`, `convTranspose3d`) and 4D `maxUnpool2d`.

## Exports

- `adaptiveAvgPool3d`, `adaptiveMaxPool3d`, `convTranspose3d`, `maxUnpool2d`

### Governance

- Max pooling reads `Elementary.larger`, so an undefined input gives an undefined pooled value.

## Grill Log

- **Q**: Why isolate 5D volumetric ops into `Volumetric3d`?
  **A**: Keeps 2D spatial modules focused and every source file strictly under 500 lines.

## Referenced by

- [[src/Kit/Nn/README]]
