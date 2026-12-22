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

## Routing

`routeRequest` computes the bucket as the 64-bit FNV-1a digest of the `requestKey` bytes (`Kit.Core.Numeric.Hash.fnv64`) modulo 100, giving a value in `[0, 99]`. A key reaches the canary version when its bucket is below `canaryPercent`, and the primary otherwise. A `canaryPercent` outside 0 to 100, or an empty `primaryVersion`, is refused with `InvalidArgument`.

## Grill Log
- **Q:** How does `RolloutRegistry.routeRequest` ensure deterministic canary traffic splits without randomness?
  **A:** It takes the digest of `requestKey` modulo 100 as the bucket and compares it with `canaryPercent`, so identical keys always reach the same model version during A/B and canary rollouts, and distinct keys spread evenly over the buckets. **RESOLVED**
- **Q:** Why a digest of the key's bytes, rather than a hash of its length?
  **A:** A hash of key lengths sends every key of one length to the same version, so a canary would catch whole groups of users instead of a fair share. The byte digest varies with every character, so the share follows the setting. _Rationale:_ even spread over distinct keys. _Rejected:_ hashing `requestKey.length()`. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(threshold > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(threshold > 0.0)`. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[test/Kit/RequestRoutingTest]] · [[examples/Project3ProductionAgent]]
