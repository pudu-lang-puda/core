---
type: module
path: "@root/src/Kit/Nn/Losses/Classification.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, losses, classification]
aliases: [Classification losses, Kit.Nn.Losses.Classification]
---

# Classification

> `@Kit.Nn.Losses.Classification`: cross-entropy, binary cross-entropy, and KL divergence over recorded operations.

## Purpose

Implements numerically stable classification losses from recorded autograd operations. Cross-entropy accepts both soft targets of the same shape and integer class indices; binary cross-entropy works on logits using a stable softplus formulation; KL divergence compares log-probabilities against target probabilities.

## Interface

### Signatures

```pudu
export fn crossEntropy(tape: &Tape, logits: &Var, targets: &Var) -> Taped[Var]
export fn crossEntropyIndices(tape: &Tape, logits: &Var, indices: &Var) -> Taped[Var]
export fn binaryCrossEntropy(tape: &Tape, logits: &Var, targets: &Var) -> Taped[Var]
export fn klDivergence(tape: &Tape, logProbabilities: &Var, targets: &Var) -> Taped[Var]
```

### Governance

- `crossEntropy` normalizes logits over the last axis with `Functions.logSoftmax`, multiplies by targets broadcast-compatible, sums the last axis and takes the mean over leading elements.
- `crossEntropyIndices` requires `indices` to hold exact integer values in `0..classes` with shape equal to the logits shape without its last axis; each index selects one flattened log-probability, and the mean negative log-probability is returned. Invalid indices fail with `InvalidArgument`.
- `binaryCrossEntropy` computes `mean(relu(x) - x t + log(1 + exp(-|x|)))` per element with a constant sign mask for the absolute value.
- `klDivergence` computes `mean(targets * (log(targets) - logProbabilities))`. A zero target contributes exactly zero to the value and to the gradient, even when its log-probability is minus infinity. A negative or NaN target is refused with `InvalidArgument`.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Composite functions]], [[Elementwise]], [[Reduce]], [[Select]], [[Tensor]], [[Error]].
- **Consumed by:** training loops, sequence losses, and [[Kit.NnTest]].

## Algorithm

1. `crossEntropy`: call `Functions.logSoftmax(logits, -1)`, multiply by targets, sum along the last axis with `keep` false to leading shape, and take the scalar mean.
2. `crossEntropyIndices`: log-softmax last axis; flatten log-probabilities to `[total]`; validate index tensor length equals leading element count and each value is an integer in range; build flat indices `row * classes + class`; gather the selected elements; scale by `-1 / rows` and sum.
3. `binaryCrossEntropy`: take logits `x` and targets `t`: `relu(x) - x * t + log(1 + exp(-|x|))`; `x * t` multiplies through `Arith.multiply`; `-|x|` uses a constant sign tensor; `exp`, `shift(1)`, `log`; add terms; mean.
4. `klDivergence`: refuse negative or NaN targets; replace zero targets by one inside `Arith.log`; replace the log-probabilities of zero targets by zero with `Select.choose`; subtract the log-probabilities, multiply by targets, take the mean. The product is exactly zero where the target is zero.

## Negative Logic (Prohibited Paths)

- Do NOT exponentiate logits before log-softmax; overflow is avoided by the shifted composite.
- Do NOT accept non-integer or out-of-range indices silently.
- Do NOT take the logarithm of a zero target unreplaced; `-inf * 0` is NaN.
- Do NOT use `log(sigmoid(x))` directly; the softplus form keeps finite gradients at large magnitudes.

## Edge Cases

- `crossEntropyIndices` with zero rows fails as a mean over an empty extent.
- Targets of rank lower than logits broadcast through multiplication for soft targets; index targets must match leading shape exactly.
- Large positive or negative logits stay finite in binary cross-entropy.

## Depth

DEPTH DEEP. Stable formulations and index validation live here. Deletion test: attention and training would restate log-softmax index gathering and softplus stability.

## Grill Log

- **Q:** Why support both soft targets and indices? **A:** Soft targets cover distillation and one-hot expectations; indices are the common classification input and need flattening logic. _Rationale:_ one stable core path serves both with different reduction. _Rejected:_ only soft targets forcing callers to build one-hot tensors. **RESOLVED**
- **Q:** Why validate indices from a tensor rather than accept an `Array[Int]`? **A:** Batch targets are naturally data tensors on the tape's host side and keep call sites uniform. _Rationale:_ losses take `Var` inputs; index validation belongs at the boundary. _Rejected:_ mixed array and variable target signatures. **RESOLVED**
- **Q:** Why mask zero targets instead of adding a small constant inside the logarithm? **A:** A constant shifts the value of every nonzero target and still leaves a nonzero term for a zero target. Masking makes the contribution exactly zero, as the definition states. _Rationale:_ the term is exactly zero where the definition says zero. _Rejected:_ adding an epsilon to the targets. **RESOLVED**

## Variants

- Rejected: a separate softmax-CE op; composition through `Functions.logSoftmax` keeps gradients automatic.

## Referenced by

[[Kit.NnTest]] · [[src/Kit/Nn/_MOC|Nn]] · [[test/Kit/TrainingSemanticsTest]]
