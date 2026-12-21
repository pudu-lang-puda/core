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

## Grill Log

- **Q**: Why place `unfold2d` and `gumbelSoftmax` in `FunctionalExt` rather than enlarging `Functional`?
  **A**: Keeps every source module comfortably under the 500-line ceiling while keeping the `Layers` tier acyclic.

## Referenced by

- [[src/Kit/Nn/README]]
