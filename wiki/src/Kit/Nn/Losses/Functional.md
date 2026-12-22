---
type: module
unit: nn
tier: Losses
source: src/Kit/Nn/Losses/Functional.pudu
---

# `Kit.Nn.Losses.Functional`

Stateless tensor-level loss functions covering smooth L1, negative log-likelihood, Poisson/Gaussian NLL, hinge embedding, margin ranking, soft margin, and focal losses.

## Exports

- `smoothL1Loss`, `nllLoss`, `poissonNllLoss`, `gaussianNllLoss`
- `hingeEmbeddingLoss`, `marginRankingLoss`, `softMarginLoss`, `focalLoss`

## Governance

- `nllLoss` refuses a class target that is not an integer, or is NaN, with `InvalidArgument`; an integer outside the classes stays `OutOfBounds`.

## Grill Log

- **Q**: Why expose stateless tensor losses alongside tape-recorded `Autograd` losses?
  **A**: Enables fast evaluation, validation metrics, and reinforcement/ranking objectives without tape allocation overhead.

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/TrainingSemanticsTest]]
