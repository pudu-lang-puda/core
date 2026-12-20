---
type: module
path: "@root/src/Kit/Distributed/Parallel/Sharding.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, tensor-parallel, pipeline-parallel, data-parallel]
---

# Sharding

> `@Kit.Distributed.Parallel.Sharding`: data-parallel gradient averaging, ColumnParallelLinear, RowParallelLinear, and 1F1B pipeline schedules.

## Grill Log
- **Q:** Does `rowParallelLinear(columnParallelLinear(x, W1), W2)` match dense `(x @ W1) @ W2`?
  **A:** Yes, to machine precision (`< 1e-12`), verifying sharded TP MLP parity with a single AllReduce. _Rationale:_ exact mathematical equivalence. _Rejected:_ approximate sharding. **RESOLVED**

## Referenced by
[[test/Kit/PeftDistributedTest]]
