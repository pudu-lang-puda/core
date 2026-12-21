---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/ConvExt.pudu
---

# `Kit.Nn.Layers.ConvExt`

Transposed 1D/2D convolutions, 1D adaptive max and $L_p$ pooling, `embeddingBag`, stochastic inverted `dropout` and `rrelu`, and `multilabelSoftMarginLoss`.

## Exports

- `BagMode` (`BagSum`, `BagMean`, `BagMax`)
- `convTranspose1d`, `convTranspose2d`, `adaptiveMaxPool1d`, `lpPool1d`
- `embeddingBag`, `dropout`, `rrelu`, `multilabelSoftMarginLoss`

## Grill Log

- **Q**: Why keep `dropout` and `rrelu` pure with an explicit `Stream` argument?
  **A**: Guarantees deterministic, reproducible stochastic layers without hidden global RNG state.

## Referenced by

- [[src/Kit/Nn/README]]
