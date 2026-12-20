---
type: module
path: "@root/src/Kit/Training/Engine/Transfer.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, transfer, classification, deep]
aliases: [Transfer, Kit.Training.Engine.Transfer]
---

# Transfer (Training Engine)

> `@Kit.Training.Engine.Transfer`: multi-class cross-entropy classification head training, accuracy evaluation, and frozen-vs-fine-tuned transfer learning support.

## Purpose

Provides fast, SIMD-accelerated cross-entropy training and top-1 accuracy evaluation for replacing and fine-tuning linear classification heads on top of frozen or partially unfrozen vision/audio/language backbones.

## Interface

```pudu
export type ClassifierHead = { weight: Tensor, bias: Tensor }
export type TransferStepReport = { loss: Float64, accuracy: Float64, gradNorm: Float64 }

export fn initHead(inFeatures: Int, numClasses: Int, seed: Int) -> Result[ClassifierHead, KitError]
export fn predictLogits(features: &Tensor, head: &ClassifierHead) -> Result[Tensor, KitError]
export fn evaluateAccuracy(features: &Tensor, targets: &Array[Int], head: &ClassifierHead) -> Result[(Float64, Float64), KitError]
export fn trainStep(features: &Tensor, targets: &Array[Int], head: &ClassifierHead, lr: Float64, weightDecay: Float64, maxGradNorm: Float64) -> Result[(ClassifierHead, TransferStepReport), KitError]
export fn fitHead(features: &Tensor, targets: &Array[Int], initial: &ClassifierHead, epochs: Int, lr: Float64, weightDecay: Float64, maxGradNorm: Float64) -> Result[(ClassifierHead, Array[TransferStepReport]), KitError]
```

## Grill Log

- **Q:** Why add a dedicated `Transfer` module in `Kit.Training.Engine`?
  **A:** Transfer learning on pretrained backbones (such as MobileNetV2's 1280-dim pooled features) requires stabilized multi-class softmax cross-entropy, L2 weight decay, gradient clipping, and top-1 accuracy tracking without building a full convolutional autograd tape over frozen layers. **Status:** RESOLVED

## Referenced by
[[test/Kit/TrainingDevTest]] · [[tools/TrainMobileNetTransfer]]
