---
type: module
path: "@root/src/Kit/Data/Loader/Collate.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, data, loader, collate, padding]
aliases: [Collate, Kit.Data.Loader.Collate]
---

# Collate

> `@Kit.Data.Loader.Collate`: how the samples of one batch become one `Batch` of stacked tensors.

## Purpose

A collation function turns a list of samples into a batch. `stacked` requires equal shapes. `padded` extends the first axis of features and labels to the longest sample in the batch, filling with given values. `seen` builds the mask that marks the rows that were not padding.

## Interface

### Signatures

```pudu
export type Collate = Attempt[Array[Sample], Batch]

export fn stacked(samples: Array[Sample]) -> Fallible[Batch]
export fn padded(feature: Float64, label: Float64) -> Collate
export fn seen(samples: &Array[Sample]) -> Fallible[Tensor]
```

### Governance

- An empty list of samples is refused with `InvalidArgument`.
- A sample without an axis cannot be padded and is refused with `ShapeMismatch`.
- `seen` answers a `[batch, longest]` mask in the boolean dtype, one for each row a sample had before padding.

### Linkage

- **Requires:** [[src/Kit/Data/Loader/Dataset]] (`Batch`, `Sample`), `Kit.Tensor.Compose.Join`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** [[src/Kit/Data/Loader/Feed]], [[test/Kit/DataFeedTest]].

## Grill Log

- **Q:** Why pad with a value passed in rather than a zero?
  **A:** Padding for features and for labels can differ, such as a class index that marks padding. _Rationale:_ the caller states the fill, so nothing is invented. _Rejected:_ a fixed default fill. **RESOLVED**
- **Q:** Why return the mask as a separate function?
  **A:** A mask is needed by the model, not by the batch, so it is computed on request from the same samples. _Rationale:_ keeps `Batch` a plain record. _Rejected:_ a mask field on every batch. **RESOLVED**

## Referenced by

- [[src/Kit/Data/_MOC]]
- [[src/Kit/Data/Loader/Feed]]
- [[test/Kit/DataFeedTest]]
