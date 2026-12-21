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

## Grill Log

- **Q**: Why implement `bceWithLogitsLoss` with `max(x, 0) - x*y + log(1 + exp(-|x|))`?
  **A**: Prevents `exp(x)` overflow for large positive logits and log-zero underflow for large negative logits.

## Referenced by

- [[src/Kit/Nn/README]]
