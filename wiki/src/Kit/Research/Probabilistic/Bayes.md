---
type: module
path: "@root/src/Kit/Research/Probabilistic/Bayes.pudu"
fidelity: Active
subsystem: "[[Research]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, research, probabilistic, bayesian, vae, elbo]
---

# Bayes (Research)

> `@Kit.Research.Probabilistic.Bayes`: Probabilistic distributions (`normalLogProb`, `gaussianKl`), reparameterization trick, Evidence Lower Bound (`elboLoss`), and variational Bayesian linear layer.

## Grill Log
- **Q:** How does `reparameterize` maintain deterministic reproducibility without global RNG state?
  **A:** Takes an explicit `Kit.Random.Sources.Stream` and returns `(nextStream, sample)` where `sample = mean + exp(0.5 * logVar) * eps`, matching the stateless RNG contract used across `Kit`. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]]
