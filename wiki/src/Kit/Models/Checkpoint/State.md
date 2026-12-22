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

## Contract

- A checkpoint records the first and second moment of every optimizer slot, in addition to the step count, the parameter store, and the other fields above.
- `restoreOptimizer(checkpoint)` returns the optimizer state, moments included, so a resumed run continues bit for bit.

## Grill Log
- **Q:** Should `Checkpoint` derive `Encode, Decode`?
  **A:** Yes; storing parameter names, shapes, and flat `Float64` arrays makes the entire checkpoint JSON-serializable for save/resume. _Rationale:_ portable, inspectable checkpoints. _Rejected:_ opaque unserializable closures. **RESOLVED**
- **Q:** Is saving only the step count enough for an optimizer to resume?
  **A:** No. Restoring only the step count restarts the moments at zero, while the bias correction still assumes they are warm, so the first updates after a resume would diverge from the uninterrupted run. Both moments are therefore checkpointed. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
[[test/Kit/StorageCodecTest]]
