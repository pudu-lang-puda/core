---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/Spatial.pudu
---

# `Kit.Nn.Layers.Spatial`

4D NCHW spatial operators for vision models: sub-pixel shuffle/unshuffle, adaptive average/max pooling, and 2D nearest/bilinear interpolation.

## Exports

- `pixelShuffle`, `pixelUnshuffle`
- `adaptiveAvgPool2d`, `adaptiveMaxPool2d`
- `interpolateNearest2d`, `interpolateBilinear2d`

## Resampling

`interpolateBilinear2d` answers `Resample.resize` to the two output extents under `Resample.Corners`, so the first and last pixels of each axis lie on its ends. `interpolateNearest2d` keeps its own rule, which takes input index `floor(output index * input extent / output extent)` on each axis.

### Governance

- Max pooling reads `Elementary.larger`, so an undefined input gives an undefined pooled value.

## Grill Log

- **Q**: Why split spatial 4D ops from elementwise functional activations?
  **A**: Keeps both `Functional` and `Spatial` below 420 lines and cleanly separates scalar activations from 4D NCHW spatial geometry.

## Referenced by

- [[src/Kit/Nn/README]]
