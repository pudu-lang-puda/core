---
type: module
path: "@root/src/Kit/Interop/Onnx/Graph.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, graph-ir]
---

# Graph (Interop)

> `@Kit.Interop.Onnx.Graph`: portable computation graph IR types (`GraphSpec`, `OpNode`) and topological connectivity validation.

## Grill Log
- **Q:** What does `validateGraph` check?
  **A:** Positive `irVersion` and `opsetVersion`, every node input defined by graph inputs or prior nodes, and every declared graph output produced. _Rationale:_ rejects dangling or cyclic exported graphs. _Rejected:_ unchecked graph export. **RESOLVED**

## Referenced by
[[test/Kit/InteropAppsTest]]
