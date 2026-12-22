---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/FunctionalExt.pudu
---

# `Kit.Nn.Layers.FunctionalExt`

Extended functional neural-network layers: bilinear projections, channel shuffle, 2D instance normalization, local response normalization, Gumbel-Softmax sampling, PReLU, threshold, pairwise distance, 2D im2col `unfold2d`, and 1D adaptive average pooling.

## Exports

- `bilinear`, `channelShuffle`, `instanceNorm2d`, `localResponseNorm`
- `gumbelSoftmax`, `prelu`, `threshold`, `pairwiseDistance`
- `unfold2d`, `adaptiveAvgPool1d`

### Governance

- Normalization reads `Elementary.sqrt` for its standard deviation, and distances read `Elementary.sqrt` and `Elementary.power`, so an undefined element gives an undefined deviation, norm, or distance.

## Grill Log

- **Q**: Why place `unfold2d` and `gumbelSoftmax` in `FunctionalExt` rather than enlarging `Functional`?
  **A**: Keeps every source module comfortably under the 500-line ceiling while keeping the `Layers` tier acyclic.

- **Q**: Which channels does `localResponseNorm` average over?
  **A**: For `size`, it takes `size / 2` channels before the current channel and `(size - 1) / 2` after it, clipped at the channel bounds. A `size` below one is refused. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(eps > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(eps > 0.0)`, `!(tau > 0.0)`, `!(p >= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
