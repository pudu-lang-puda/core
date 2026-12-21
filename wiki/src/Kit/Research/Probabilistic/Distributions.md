---
type: module
unit: research
tier: Probabilistic
source: src/Kit/Research/Probabilistic/Distributions.pudu
---

# `Kit.Research.Probabilistic.Distributions`

Probability distributions covering Normal, Uniform, Bernoulli, Categorical, Exponential, Laplace, Beta, Gamma, and Poisson log-densities, entropies, CDF, closed-form KL divergence, sampling, and probability/logit conversions.

## Exports

- `normalLogProb`, `normalEntropy`, `normalCdf`, `normalKl`
- `uniformLogProb`, `bernoulliLogProb`, `bernoulliSample`
- `categoricalEntropy`, `categoricalSample`
- `exponentialLogProb`, `laplaceLogProb`, `betaLogProb`, `gammaLogProb`, `poissonLogProb`
- `clampProbs`, `probsToLogits`, `logitsToProbs`

## Grill Log

- **Q**: Why reuse `Kit.Tensor.Ops.Special.Lgamma` and `Erf`?
  **A**: Keeps transcendental special functions single-sourced in Layer 1 (`Kit.Tensor`) and guarantees identical precision across units.

## Referenced by

- [[src/Kit/Research/README]]
