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

## Governance

- The logarithms read `Kit.Core.Numeric.Elementary`, so an undefined value stays undefined instead of becoming a finite log.

## Grill Log

- **Q**: Why read the log-gamma from `Kit.Core.Numeric.Gamma` and the normal CDF from `Kit.Tensor.Ops.Special`?
  **A**: The log-gamma terms of the Beta, Gamma, and Poisson densities need one scalar definition with its limits at its zeros, and `Gamma.logGamma` is that definition in core. The normal CDF still reads `Special.Ndtr`, which reads the core error function. _Rationale:_ identical values across the units that share a formula. _Rejected:_ the tensor lift of `Lgamma` per call, which built a one-element tensor for each scalar. **RESOLVED**
- **Q**: Why are probabilities checked as "accept when in range" and not "refuse when out of range"?
  **A**: Every comparison with NaN is false, so a check that looks for bad values (`p < 0.0 || p > 1.0`) lets NaN through as a valid probability. A check that accepts only values inside the range (`p >= 0.0 && p <= 1.0`) is false for NaN and refuses it with the same `InvalidArgument` as an out-of-range value. `bernoulliSample`, `categoricalEntropy`, and `categoricalSample` apply this rule to every probability they read. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(scale > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(scale > 0.0)`, `!(scale1 > 0.0)`, `!(scale2 > 0.0)`, and others. **RESOLVED**

## Referenced by

- [[src/Kit/Research/README]]
- [[src/Kit/Core/Numeric/Gamma]]
- [[test/Kit/FailureStateTest]]
- [[test/Kit/UndefinedArgumentTest]]
