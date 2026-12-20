---
type: module
path: "@root/src/Kit/Training/Precision/Scaler.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, mixed-precision, grad-scaler]
---

# Scaler

> `@Kit.Training.Precision.Scaler`: dynamic loss scaling (`GradScaler`) with overflow detection, backoff, and clean-step growth.

## Grill Log
- **Q:** What happens when an unscaled gradient contains NaN or Inf?
  **A:** `unscaleGrads` reports `foundOverflow = true`, the optimizer step is skipped, and `update` multiplies `scale` by `backoffFactor` (0.5). _Rationale:_ prevents weight corruption under low-precision overflow. _Rejected:_ stepping with NaN gradients. **RESOLVED**

## Referenced by
[[src/Kit/Training/Engine/Trainer]] · [[test/Kit/TrainingTest]]
