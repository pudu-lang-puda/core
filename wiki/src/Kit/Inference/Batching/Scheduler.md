---
type: module
path: "@root/src/Kit/Inference/Batching/Scheduler.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, batching, scheduler]
---

# Scheduler (Inference)

> `@Kit.Inference.Batching.Scheduler`: Continuous dynamic batching scheduler with token-budget admission, priority preemption, and per-step utilization accounting.

## Grill Log
- **Q:** How does the continuous batching scheduler pack prefill and decode requests within a fixed token budget?
  **A:** On every step, active `Running` requests each reserve 1 decode token first (preserving in-flight KV state); if the running set exceeds `maxBatchTokens`, the lowest-priority running requests are moved to `Preempted`. Remaining capacity admits `Preempted` and `Waiting` requests ordered by priority, charging `promptLen` tokens on initial prefill and 1 token per subsequent decode step, then retiring requests whose `generated >= maxNewTokens` to `Completed`. _Rationale:_ iteration-level continuous batching maximizes GPU token-budget utilization without static-batch padding waste. _Rejected:_ static batch-to-completion scheduling. **RESOLVED**

## Referenced by
[[test/Kit/InferenceTest]] · [[test/Kit/StressTest]]
