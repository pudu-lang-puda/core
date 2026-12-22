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

- The hinge terms of `hingeEmbeddingLoss` and `marginRankingLoss` read `Elementary.larger`, so an undefined element keeps an undefined term and loss.
- The log terms read `Kit.Core.Numeric.Elementary`, so an undefined value stays undefined instead of becoming a finite log.

## Grill Log

- **Q**: Why expose stateless tensor losses alongside tape-recorded `Autograd` losses?
  **A**: Enables fast evaluation, validation metrics, and reinforcement/ranking objectives without tape allocation overhead.
- **Q**: Why does `softMarginLoss` read `ln(1 + exp(z))` from core?
  **A**: The soft margin term is the softplus of `z`. `Kit.Core.Numeric.Elementary.softplus` takes the larger exponent out first, so large `z` does not overflow and small `z` keeps its digits. _Rationale:_ one definition for every softplus in the package. _Rejected:_ a switch to `z` above a fixed threshold, which leaves a discontinuity at the threshold. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(beta > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(beta > 0.0)`, `!(eps > 0.0)`, `!(gamma >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/TrainingSemanticsTest]]
- [[test/Kit/UndefinedArgumentTest]]
