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

### Governance

- `adaptiveLogSoftmaxWithLoss` reads `Elementary.logSumExp`, so an undefined logit gives an undefined loss. `klDiv` reads `Elementary.log`, so a negative or undefined target gives an undefined value. `fractionalMaxPool2d` reads `Elementary.larger`, so an undefined input gives an undefined pooled value.

## Grill Log

- **Q**: Why delegate 2D spatial, grid, unfold, and rank-specific instance norm calls to `Spatial`, `GridAndPool`, `FunctionalExt`, and `PadOps`?
  **A**: Avoids duplicating kernel loops while exposing unified ergonomic entry points at the `Layers` tier. **RESOLVED**
- **Q**: Why parameterize `fractionalMaxPool2d` with explicit `ratioH` and `ratioW` values in `[0.0, 1.0)`?
  **A**: Keeps the layer pure and deterministic without hidden global random state, while callers can supply draws from a seeded `Stream`. **RESOLVED**
- **Q**: Why does `binaryCrossEntropyWithLogits` read its logistic term from core?
  **A**: The term is `log(1 + exp(-|x|))`, which is the softplus of `-|x|`. `Kit.Core.Numeric.Elementary.softplus` keeps its digits when the exponential is small. _Rationale:_ one softplus for every logistic loss in the unit. _Rejected:_ a local logarithm with a zero fallback. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(ratioH >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(ratioH >= 0.0)`, `!(ratioH < 1.0)`, `!(ratioW >= 0.0)`, and others. **RESOLVED**

- **Q**: How are the window starts of `fractionalMaxPool2d` chosen?
  **A**: The starts advance by the pace `(input - kernel) / (outputs - 1)`, offset so that the first start is zero, and the last window always ends at the last element. A single output takes the one window that ends at the last element. _Rationale:_ the outputs spread over the whole input and no window overhangs it. **RESOLVED**
- **Q**: What does `klDiv` return for a target that is negative or undefined?
  **A**: An undefined value. The term reads `Elementary.log`, which is undefined below zero, and an undefined target stays undefined. A target of zero contributes zero. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
