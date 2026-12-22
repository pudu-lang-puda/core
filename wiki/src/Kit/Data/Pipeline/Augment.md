---
type: module
path: "@root/src/Kit/Data/Pipeline/Augment.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, pipeline, augment, random]
aliases: [Augment, Kit.Data.Pipeline.Augment]
---

# Augment

> `@Kit.Data.Pipeline.Augment`: random changes to images, spectrograms, and whole batches.

## Purpose

An `Augment` takes a stream and a tensor and answers the changed tensor with the next stream, so a change can be repeated from its seed. Changes on one tensor are `[C, H, W]` images or `[frequency, time]` spectrograms. Batch changes mix the rows of `[N, C, H, W]` batches. Settings are checked when the change runs, before any draw.

## Interface

### Signatures

```pudu
export type Augment = fn(&Stream, Tensor) -> Drawn[Tensor]
export type BatchAugment = fn(&Stream, Batch) -> Drawn[Batch]

export fn chain(changes: &Array[Augment]) -> Augment
export fn crop(height: Int, width: Int, border: Int) -> Augment
export fn flip(chance: Float64, axis: Int) -> Augment
export fn erase(chance: Float64, least: Float64, most: Float64, value: Float64) -> Augment
export fn brightness(strength: Float64) -> Augment
export fn contrast(strength: Float64) -> Augment
export fn maskBands(bands: Int, times: Int) -> Augment
export fn mixup(alpha: Float64) -> BatchAugment
export fn cutmix(alpha: Float64) -> BatchAugment
```

### Governance

- `crop` needs rank three, a border of zero or more, and a window that fits the padded image. Otherwise it is refused with `InvalidArgument`.
- `erase` needs rank three and an erased share in `(0, 1]` with `least <= most`. The rectangle's sides differ by a factor of three at most.
- `brightness` and `contrast` take a strength in `[0, 1]`, and the factor is drawn from `[1 - strength, 1 + strength]`.
- `maskBands` needs rank two and masks no more bands or frames than the spectrogram has.
- `mixup` and `cutmix` need floating features and labels that are shares of classes, with rank at least two. Class numbers are refused.
- `cutmix` needs rank four. Its labels are blended by the share of the image that was kept.
- `chain` runs every change in order, each on the stream the previous one left.

### Linkage

- **Requires:** [[src/Kit/Data/Loader/Dataset]] (`Batch`), [[src/Kit/Data/Loader/Sampler]], `Kit.Random.Sources.Sampling`, `Kit.Random.Sources.Stream`, `Kit.Tensor.Compose.Join`, `Kit.Tensor.Layout.Transform`, `Kit.Tensor.Layout.View`, `Kit.Tensor.Ops.Math`.
- **Consumed by:** [[test/Kit/DataFeedTest]].

## Grill Log

- **Q:** Why does each change hand on its stream instead of taking a seed?
  **A:** Changes in a chain then draw from one sequence, and a repeat from the same seed reproduces every draw. _Rationale:_ a seed per change would couple unrelated draws. _Rejected:_ a seed argument per change. **RESOLVED**
- **Q:** Why are class numbers refused for mixing?
  **A:** A blend of two class numbers is not a class. Mixing needs one share per class. _Rationale:_ the labels must mean what the blend says. _Rejected:_ rounding the blend to a class. **RESOLVED**

## Referenced by

- [[src/Kit/Data/_MOC]]
- [[test/Kit/DataFeedTest]]
