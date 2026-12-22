---
type: module
path: "@root/src/Kit/Research/Learning/Paradigms.pudu"
fidelity: Active
subsystem: "[[Research]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, research, ssl, rl, maml, ewc, causal]
---

# Paradigms (Research)

> `@Kit.Research.Learning.Paradigms`: Self-supervised learning (`infoNceLoss`, `maskedPredictionLoss`), off-policy RL (`dqnBellmanLoss`, `sacSoftTarget`), meta-learning (`mamlInnerStep`), continual learning (`ewcPenalty`), and causal inference (`scmDoIntervene`, `ateEstimate`).

### Governance

- The log-denominator reads `Elementary.log`, and the normalizing norm reads `Elementary.sqrt`, so an undefined value gives an undefined log-probability or an undefined normalized vector.

## Grill Log
- **Q:** How does `ewcPenalty` mitigate catastrophic forgetting across sequential tasks?
  **A:** Penalizes parameter drift from the anchor task weights `theta*` weighted by diagonal Fisher information `F_i`: `0.5 * lambda * sum_i F_i * (theta_i - theta*_i)^2`, preserving high-curvature directions critical to prior tasks. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(temperature > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(temperature > 0.0)`. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[test/Kit/UndefinedArgumentTest]]
