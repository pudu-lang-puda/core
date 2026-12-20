---
type: module
path: "@root/src/Kit/Distributed/Schemas/Topology.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, schemas]
---

# Topology (Schemas)

> `@Kit.Distributed.Schemas.Topology`: dedicated validation schema for `ProcessGrid`.

## Grill Log
- **Q:** What bounds guard `ProcessGrid`?
  **A:** Every parallel degree (`dataParallel`, `tensorParallel`, `pipelineParallel`) must be `>= 1`. _Rationale:_ prevents division by zero in sharding. _Rejected:_ unchecked grids. **RESOLVED**

## Referenced by
[[src/Kit/Distributed/Parallel/Sharding]]
