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

## Mixed precision

`mixedPrecision` opens a `Float16` region for the forward pass of every step in [[src/Kit/Training/Engine/Trainer]], in addition to loss scaling. Parameters and optimizer state keep their own dtype.

## Grill Log
- **Q:** Should `mixedPrecision` change the dtype of the parameters?
  **A:** No. It changes only the forward pass. _Rationale:_ small optimizer updates would be lost in 16 bits, so the parameters and the optimizer state stay in their own dtype. _Rejected:_ storing parameters in half precision. **RESOLVED**
- **Q:** Should `TrainerConfig` derive `Show, Ord, Encode, Decode`?
  **A:** Yes; training configs are serializable experiment artifacts. _Rationale:_ reproducibility. _Rejected:_ non-serializable structs. **RESOLVED**

## Referenced by
[[src/Kit/Training/Schemas/Options]] · [[src/Kit/Training/Engine/Trainer]]
