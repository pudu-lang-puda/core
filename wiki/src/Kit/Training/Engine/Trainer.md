---
type: module
path: "@root/src/Kit/Training/Engine/Trainer.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, trainer]
---

# Trainer

> `@Kit.Training.Engine.Trainer`: end-to-end training and validation loop with gradient accumulation, dynamic scaling, clipping, LR scheduling, and early stopping.

## Grill Log
- **Q:** How does gradient accumulation interact with loss scaling and optimizer steps?
  **A:** Gradients are accumulated across `gradAccumSteps` micro-batches, divided by `gradAccumSteps`, unscaled via `GradScaler`, clipped, and applied only on accumulation boundaries (or end-of-epoch remainder). _Rationale:_ exact equivalence to larger effective batch size. _Rejected:_ stepping on every micro-batch. **RESOLVED**

## Referenced by
[[test/Kit/TrainingTest]]
