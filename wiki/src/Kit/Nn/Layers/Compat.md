---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/Compat.pudu
---

# `Kit.Nn.Layers.Compat`

Volumetric 3D padding layers, unified interpolation/upsampling/unfold/grid-sampling/instance-norm facades, stateless KL/BCE/triplet/adaptive-log-softmax losses, and 2D fractional max pooling.

## Exports

- `constantPad3d`, `zeroPad3d`, `reflectionPad3d`, `replicationPad3d`, `circularPad3d`
- `upsampleNearest`, `upsampleBilinear`, `interpolate`
- `unfold`, `affineGrid`, `gridSample`, `instanceNorm`
- `klDiv`, `binaryCrossEntropyWithLogits`, `tripletMarginWithDistanceLoss`, `adaptiveLogSoftmaxWithLoss`
- `fractionalMaxPool2d`

## Grill Log

- **Q**: Why delegate 2D spatial, grid, unfold, and rank-specific instance norm calls to `Spatial`, `GridAndPool`, `FunctionalExt`, and `PadOps`?
  **A**: Avoids duplicating kernel loops while exposing unified ergonomic entry points at the `Layers` tier. **RESOLVED**
- **Q**: Why parameterize `fractionalMaxPool2d` with explicit `ratioH` and `ratioW` values in `[0.0, 1.0)`?
  **A**: Keeps the layer pure and deterministic without hidden global random state, while callers can supply draws from a seeded `Stream`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
