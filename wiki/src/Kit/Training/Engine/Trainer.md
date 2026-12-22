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

> `@Kit.Training.Engine.Trainer`: end-to-end training and validation loop (`fit`, `resumeFit`, `evaluate`) with gradient accumulation, dynamic scaling, clipping, LR scheduling, checkpoint resumption, and early stopping.

## Grill Log
- **Q:** How does gradient accumulation interact with loss scaling and optimizer steps?
  **A:** Gradients are accumulated across `gradAccumSteps` micro-batches, divided by `gradAccumSteps`, unscaled via `GradScaler`, clipped, and applied only on accumulation boundaries (or end-of-epoch remainder). _Rationale:_ exact equivalence to larger effective batch size. _Rejected:_ stepping on every micro-batch. **RESOLVED**
- **Q:** How does `resumeFit` guarantee exact continuation after an interrupted run?
  **A:** It accepts the previously saved `(params, optState, scaler, startStep, startEpoch)` and continues the LR schedule from `startStep` and RNG seed offset from `startEpoch`, matching an uninterrupted run step-for-step. **RESOLVED**
- **Q:** How does the learning-rate schedule reach parameter groups?
  **A:** Each step takes its config from `Optimizers.withRate`, which scales every group's rate by the same factor as the base rate. _Rationale:_ the schedule moves the whole configuration, so groups keep their ratios. _Rejected:_ scheduling only the base rate. **RESOLVED**

## Referenced by
[[test/Kit/TrainingTest]] · [[test/Kit/TrainingDevTest]] · [[tools/TrainTinyGpt]] · [[test/Kit/ModuleHooksTest]]
