---
type: module
path: "@root/src/Kit/Distributed/Collectives/Comm.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, collectives]
---

# Comm

> `@Kit.Distributed.Collectives.Comm`: `allReduce`, `broadcast`, `allGather`, and `reduceScatter` collectives dispatched via const factory tables.

## Grill Log
- **Q:** How does `ReduceOp` dispatch reductions?
  **A:** Const factory table `REDUCERS` mapping `Sum`, `Mean`, and `Max` to their tensor reduction kernels. _Rationale:_ obeys Kind factory law. _Rejected:_ match ladder. **RESOLVED**

## Referenced by
[[src/Kit/Distributed/Parallel/Sharding]] · [[test/Kit/PeftDistributedTest]] · [[src/Kit/Distributed/Process/Collective]] · [[test/Kit/ProcessGroupTest]]
