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
- **Q**: Why are probabilities checked as "accept when in range" and not "refuse when out of range"?
  **A**: Every comparison with NaN is false, so a check that looks for bad values (`p < 0.0 || p > 1.0`) lets NaN through as a valid probability. A check that accepts only values inside the range (`p >= 0.0 && p <= 1.0`) is false for NaN and refuses it with the same `InvalidArgument` as an out-of-range value. `bernoulliSample`, `categoricalEntropy`, and `categoricalSample` apply this rule to every probability they read. **RESOLVED**

## Referenced by

- [[src/Kit/Research/README]]
- [[test/Kit/FailureStateTest]]
