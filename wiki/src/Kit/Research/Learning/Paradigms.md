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

## Grill Log
- **Q:** How does `ewcPenalty` mitigate catastrophic forgetting across sequential tasks?
  **A:** Penalizes parameter drift from the anchor task weights `theta*` weighted by diagonal Fisher information `F_i`: `0.5 * lambda * sum_i F_i * (theta_i - theta*_i)^2`, preserving high-curvature directions critical to prior tasks. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]]
