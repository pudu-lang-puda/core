---
type: module
path: "@root/src/Kit/Nn/Losses/Metric.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, losses, metric]
aliases: [Metric losses, Kit.Nn.Losses.Metric]
---

# Metric

> `@Kit.Nn.Losses.Metric`: triplet margin and contrastive losses over recorded operations.

## Purpose

Provides embedding losses used for similarity learning. Both reduce pairwise Euclidean distances over the last feature axis with a small constant smoothing term so the square root is differentiable at zero, and both return a rank-zero mean loss.

## Interface

### Signatures

```pudu
export fn triplet(tape: &Tape, anchor: &Var, positive: &Var, negative: &Var, margin: Float64) -> Result[(Tape, Var), KitError]
export fn contrastive(tape: &Tape, first: &Var, second: &Var, labels: &Var, margin: Float64) -> Result[(Tape, Var), KitError]
```

### Governance

- `triplet` requires anchor, positive, and negative of identical shape and rank at least two; `margin` must be non-negative. Loss is the mean of `relu(d(anchor, positive) - d(anchor, negative) + margin)`.
- `contrastive` requires `first` and `second` of identical shape and rank at least two, and `labels` of shape equal to the embeddings without the last axis; labels are one for similar pairs and zero for dissimilar pairs. Loss is the mean of `0.5 y d^2 + 0.5 (1 - y) relu(margin - d)^2`.
- Distances are `sqrt(sum(difference^2, last axis) + 1e-12)`.
- Negative margins or shape mismatches fail with `InvalidArgument` or `ShapeMismatch`.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Reduce]], [[Create]], [[Tensor]], [[Error]].
- **Consumed by:** embedding trainers and [[Kit.NnTest]].

## Algorithm

1. `triplet`: validate shapes and margin; compute both pairwise distances over the last axis; subtract the negative distance from the positive distance; shift by margin; rectifier; mean.
2. `contrastive`: validate shapes and margin; compute pairwise distance over the last axis; similar term `labels * d^2`; dissimilar mask `1 - labels`; hinge `relu(margin - d)`; dissimilar term `(1 - labels) * hinge^2`; add, scale by one half, mean.

## Negative Logic (Prohibited Paths)

- Do NOT take `sqrt` of zero distance without the smoothing term; its gradient would be NaN.
- Do NOT compare label values inside the loss; labels enter as a recorded tensor so callers can weight pairs.
- Do NOT omit shape validation.

## Edge Cases

- Identical embeddings yield distance near one millionth rather than zero, with finite gradient.
- A margin of zero with an already ordered triplet yields exactly zero loss by rectifier output.
- Contrastive labels other than zero or one act as linear weights between the two terms; callers normally pass zero/one tensors.

## Depth

DEPTH MODERATE. Distance smoothing and piecewise assembly are shared between both losses. Deletion test: both formulas would repeat smoothing constants and shape rules.

## Grill Log

- **Q:** Why add `1e-12` inside the square root? **A:** To keep the derivative finite when embeddings coincide. _Rationale:_ training pairs can start equal; a bare norm has undefined gradient at zero. _Rejected:_ clamping the denominator after sqrt, which still differentiates the non-smooth point. **RESOLVED**
- **Q:** Why require rank two? **A:** Embedding losses have a feature axis and a pair axis; lower ranks have no feature axis to reduce. _Rationale:_ an explicit rank error is clearer than reducing over an unintended axis. _Rejected:_ treating rank-one input as a single feature vector. **RESOLVED**

## Variants

- Rejected: squared-distance triplet without sqrt; the documented Euclidean form uses smoothed distance.

## Referenced by

[[Kit.NnTest]] · [[src/Kit/Nn/_MOC|Nn]]
