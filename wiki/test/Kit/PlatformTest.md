---
type: test
path: "@root/test/Kit/PlatformTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, research, platform, bayes, gnn, egnn, fno, hpo, data-engineering, serving, agents]
---

# PlatformTest

> `@Test.Kit.PlatformTest`: Comprehensive verification of `Kit.Research` (Bayes, GCN/GAT/E(n)-equivariant EGNN, InfoNCE/MAE/DQN/SAC/MAML/EWC/SCM, FNO1d), Flow Matching, Experiment/HPO/EvalHarness, Data Engineering (dedup, quality, lineage, FeatureStore), Production Serving (pruning, distillation, latency, drift, canary rollout), and Agent Orchestrator (memory + HITL durable workflows).

## Grill Log
- **Q:** How does `PlatformTest` prove E(n) equivariance of `Gnn.egnnLayer`?
  **A:** Rotates input coordinates by 90 degrees and translates them by `(5.0, -3.0)`, runs `egnnLayer` on both original and transformed coordinates, and asserts that output coordinates transform identically (`< 1e-11`) while output node features remain strictly invariant (`< 1e-11`). **RESOLVED**
