---
type: module
unit: nn
tier: Losses
source: src/Kit/Nn/Losses/Ranking.pudu
---

# `Kit.Nn.Losses.Ranking`

Stateless metric-learning, ranking, and numerically stable classification/regression losses over `Kit.Tensor`.

## Exports

- `bceWithLogitsLoss`, `l1Loss`, `mseLoss`, `huberLoss`
- `cosineEmbeddingLoss`, `tripletMarginLoss`, `multiMarginLoss`

### Governance

- The cosine denominator and the margin distances read `Elementary.sqrt`, so an undefined element gives an undefined similarity or loss.

- The hinge terms of `cosineEmbeddingLoss` and `tripletMarginLoss` read `Elementary.larger`, so an undefined element keeps an undefined term and loss.

## Grill Log

- **Q**: Why implement `bceWithLogitsLoss` with `max(x, 0) - x*y + log(1 + exp(-|x|))`?
  **A**: Prevents `exp(x)` overflow for large positive logits and log-zero underflow for large negative logits. The last term is `Kit.Core.Numeric.Elementary.softplus(-|x|)`, which keeps its digits when the exponential is small.
- **Q**: Why does the ranking module take its logarithm from core?
  **A**: A fallback constant such as `-100` is not a limit of the function, and `Elementary.softplus` has the true limits. _Rationale:_ one definition and no invented constant. _Rejected:_ a local logarithm with a fallback constant. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(delta > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(delta > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
