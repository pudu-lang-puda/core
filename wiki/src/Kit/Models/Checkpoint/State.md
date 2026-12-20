---
type: module
path: "@root/src/Kit/Models/Checkpoint/State.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, checkpoint]
---

# State (Checkpoint)

> `@Kit.Models.Checkpoint.State`: serializable training checkpoints capturing step, epoch, loss, model config, parameter store, and optimizer step.

## Grill Log
- **Q:** Should `Checkpoint` derive `Encode, Decode`?
  **A:** Yes; storing parameter names, shapes, and flat `Float64` arrays makes the entire checkpoint JSON-serializable for save/resume. _Rationale:_ portable, inspectable checkpoints. _Rejected:_ opaque unserializable closures. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
