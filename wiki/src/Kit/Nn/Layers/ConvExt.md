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

### Governance

- Max pooling reads `Elementary.larger`, and p-norm pooling reads `Elementary.power`, so an undefined element gives an undefined pooled value or norm.

## Grill Log

- **Q**: Why keep `dropout` and `rrelu` pure with an explicit `Stream` argument?
  **A**: Guarantees deterministic, reproducible stochastic layers without hidden global RNG state.
- **Q**: Why does `multilabelSoftMarginLoss` read its logistic term from core?
  **A**: Its per-class term is the softplus of `-|x|`, which `Kit.Core.Numeric.Elementary.softplus` computes from the core definition. _Rationale:_ one softplus for every logistic loss in the unit. _Rejected:_ a local logarithm with a zero fallback. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p > 0.0)`, `!(p >= 0.0)`, `!(p < 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
