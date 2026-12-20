---
type: module
path: "@root/src/Kit/Inference/Serving/Production.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, serving, pruning, distillation, drift, rollout]
---

# Production (Inference)

> `@Kit.Inference.Serving.Production`: Model compression (`magnitudePrune`, `distillationLoss`), production observability (`latencySummary` p50/p95/p99), distribution drift detection (`detectDrift` PSI), and deterministic canary/shadow `RolloutRegistry`.

## Grill Log
- **Q:** How does `RolloutRegistry.routeRequest` ensure deterministic canary traffic splits without randomness?
  **A:** Hashes `requestKey` modulo 100 into `[0, 99]` and compares against `canaryPercent`, routing identical keys consistently to the same model version during A/B and canary rollouts. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[examples/Project3ProductionAgent]]
