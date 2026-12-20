---
type: module
path: "@root/src/Kit/Training/Config/Options.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, config]
---

# Options (Training)

> `@Kit.Training.Config.Options`: `TrainerConfig` for epochs, gradient accumulation, mixed precision, and early stopping.

## Grill Log
- **Q:** Should `TrainerConfig` derive `Show, Ord, Encode, Decode`?
  **A:** Yes; training configs are serializable experiment artifacts. _Rationale:_ reproducibility. _Rejected:_ non-serializable structs. **RESOLVED**

## Referenced by
[[src/Kit/Training/Schemas/Options]] · [[src/Kit/Training/Engine/Trainer]]
