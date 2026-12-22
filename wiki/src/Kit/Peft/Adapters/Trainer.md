---
type: module
path: "@root/src/Kit/Peft/Adapters/Trainer.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, lora, trainer, adamw]
aliases: [LoraTrainer, Kit.Peft.Adapters.Trainer]
---

# Trainer (Peft Adapters)

> `@Kit.Peft.Adapters.Trainer`: explicit-gradient cross-entropy LoRA training, multi-microbatch gradient accumulation, global L2 gradient clipping, and decoupled AdamW updates for frozen-backbone fine-tuning.

## Purpose

Trains LoRA `(A, B)` adapters over frozen base activations and logits with exact analytical gradients and whole-lane `Std.Lanes` AdamW updates, enabling real fine-tuning of 100M+ parameter models within an 8 GB unified-memory budget.

## Interface

```pudu
export type LoraGrad = { loss: Float64, gradA: Tensor, gradB: Tensor, gradNorm: Float64 }
export type LoraAdamState = { mA: Tensor, vA: Tensor, mB: Tensor, vB: Tensor, step: Int }

export fn loraLinearGrad(input: &Tensor, dOut: &Tensor, adapter: &LoraAdapter) -> Fallible[(LoraGrad, Tensor)]
export fn loraCrossEntropyGrad(hidden: &Tensor, baseLogits: &Tensor, targets: &Array[Int], adapter: &LoraAdapter) -> Fallible[LoraGrad]
export fn accumulateLoraGrads(accum: &LoraGrad, incoming: &LoraGrad) -> Fallible[LoraGrad]
export fn scaleLoraGrad(grad: &LoraGrad, factor: Float64) -> Fallible[LoraGrad]
export fn initialAdamState(adapter: &LoraAdapter) -> Fallible[LoraAdamState]
export fn loraAdamWStep(adapter: &LoraAdapter, grad: &LoraGrad, state: &LoraAdamState, lr: Float64, beta1: Float64, beta2: Float64, eps: Float64, weightDecay: Float64, maxGradNorm: Float64) -> Fallible[(LoraAdapter, LoraAdamState)]
```

### Governance

- Gradient norms read `Elementary.sqrt`, and the log-sum reads `Elementary.log`, so an undefined gradient gives an undefined norm and an undefined log-probability.

## Grill Log

- **Q:** Why keep LoRA gradient computation and AdamW updates in `Kit.Peft.Adapters.Trainer` separate from `Lora.pudu`?
  **A:** Keeps `Lora.pudu` focused on adapter attachment, forward, merge/unmerge, and persistence, while `Trainer.pudu` owns training state, gradient accumulation, and AdamW optimization — keeping both modules cohesive and well below 500 lines. **Status:** RESOLVED

## Referenced by
[[src/Kit/Peft/Adapters/Lora]] · [[test/Kit/TrainingDevTest]] · [[tools/TrainSmolLm2Lora]]
