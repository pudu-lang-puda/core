---
type: module
path: "@root/src/Kit/Distributed/Config/Topology.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, topology]
---

# Topology

> `@Kit.Distributed.Config.Topology`: `ReduceOp` and 3D `ProcessGrid` (`dataParallel`, `tensorParallel`, `pipelineParallel`).

## Grill Log
- **Q:** How is world size computed?
  **A:** `dataParallel * tensorParallel * pipelineParallel`. _Rationale:_ orthogonal 3D parallelism product. _Rejected:_ flat rank count only. **RESOLVED**

## Referenced by
[[src/Kit/Distributed/Schemas/Topology]] · [[src/Kit/Distributed/Collectives/Comm]] · [[src/Kit/Distributed/Parallel/Sharding]] · [[src/Kit/Distributed/Process/Frame]] · [[src/Kit/Distributed/Process/Group]] · [[src/Kit/Distributed/Process/Collective]]
