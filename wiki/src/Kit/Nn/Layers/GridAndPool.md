---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/GridAndPool.pudu
---

# `Kit.Nn.Layers.GridAndPool`

Spatial Transformer Network 2D coordinate grid generation (`affineGrid2d`) and bilinear sampling (`gridSample2d`), 2D $L_p$ pooling (`lpPool2d`), 1D max unpooling (`maxUnpool1d`), and `multilabelMarginLoss`.

## Exports

- `affineGrid2d`, `gridSample2d`, `lpPool2d`, `maxUnpool1d`, `multilabelMarginLoss`

## Grill Log

- **Q**: How does `gridSample2d` handle out-of-bounds sampling coordinates?
  **A**: Uses zero-padding outside `[0, H) x [0, W)` with bilinear weighting across the four nearest pixels.

## Referenced by

- [[src/Kit/Nn/README]]
