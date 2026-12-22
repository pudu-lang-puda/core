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

## Sampling

`affineGrid2d` answers `Resample.affineGrid` under `Resample.Corners`. `gridSample2d` answers `Resample.sample` under the same rule, so the grid's corners lie on the corners of the input. Neighbours of a sampling point that fall outside the input read zero.

### Governance

- p-norm pooling reads `Elementary.power`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: How does `gridSample2d` handle out-of-bounds sampling coordinates?
  **A**: Uses zero-padding outside `[0, H) x [0, W)` with bilinear weighting across the four nearest pixels.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
