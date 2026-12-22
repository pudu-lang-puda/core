---
type: module
path: "@root/src/Kit/Peft/Adapters/Decomposed.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, lora, adapters, decomposed]
aliases: [Decomposed, Kit.Peft.Adapters.Decomposed]
---

# Decomposed

> `@Kit.Peft.Adapters.Decomposed`: weight-decomposed adapters. Each output column keeps a learned magnitude, and the low-rank update changes only its direction.

## Purpose

A plain low-rank update changes the direction and the size of each output column together. This adapter keeps the size of each column in a magnitude vector. The low-rank update changes only the direction, which is the column divided by its Euclidean length. A new adapter starts with the magnitude equal to the column lengths of the base weight, so it changes nothing.

## Interface

### Signatures

```pudu
export type DecomposedAdapter = { lora: LoraAdapter, magnitude: Tensor }
export fn decompose(baseWeight: &Tensor, lora: LoraAdapter) -> Fallible[DecomposedAdapter]
export fn mergeDecomposed(baseWeight: &Tensor, adapter: &DecomposedAdapter) -> Fallible[Tensor]
export type Factors = { a: Var, b: Var, magnitude: Var }
export fn project(tape: &Tape, input: &Var, baseWeight: &Var, factors: &Factors, scale: Float64) -> Taped[Var]
```

### Governance

- Weights are `[inDim, outDim]`. Inputs are rows of `[..., inDim]`. Each output has one column of the weight, so the column is the unit that is normalized.
- `scale` is `alpha / rank` of the wrapped [[src/Kit/Peft/Adapters/Lora]] adapter. `mergeDecomposed` and `project` read the same value.
- Shapes must agree: the base weight `[inDim, outDim]`, `a` `[inDim, rank]`, `b` `[rank, outDim]`, and the magnitude `[outDim]`. A disagreement is refused with `ShapeMismatch`.
- A column of length zero has no direction. `decompose` refuses it in the base weight. `mergeDecomposed` and `project` refuse it in the adapted weight. Each refuses it with `InvalidArgument`.

### Linkage

- **Requires:** [[src/Kit/Peft/Adapters/Lora]] (the wrapped adapter), [[src/Kit/Autograd/Graph/Tape]], [[src/Kit/Autograd/Ops/Smooth]] (square root of the lengths).
- **Consumed by:** [[test/Kit/PreferenceAdapterTest]].

## Algorithm

1. `decompose` sets the magnitude to the column lengths of the base weight, `sqrt(sum over rows of W^2)`. It answers the wrapped adapter with that magnitude.
2. The adapted weight is `V = W + scale * (A @ B)`. Its column lengths are `n_j = sqrt(sum over rows of V^2)`.
3. The output weight is `W' = magnitude * V / n`, scaled per column. With `B` at zero, `V = W` and the magnitude equals the lengths, so `W' = W`.
4. `mergeDecomposed` builds `W'` with tensor operations and answers it. It does not record a tape.
5. `project` builds `V` on the tape, with a matrix product for `A @ B`. It takes the lengths `n` with a square, a sum over rows, and [[src/Kit/Autograd/Ops/Smooth]] `sqrt`. It forms `magnitude / n`, and answers `(input @ V)` with its columns scaled by that ratio. This equals `input @ W'` and touches fewer elements.

## Negative Logic (Prohibited Paths)

- Do NOT treat the lengths as constants in `project`. They depend on `A` and `B`. A constant length gives a wrong gradient for both.
- Do NOT normalize rows. The normalized unit is the column, because each output is one column.
- Do NOT set the magnitude to ones at creation. The base output would be rescaled before any training.

## Edge Cases

- With `B` all zeros, the adapter leaves the weight unchanged in value.
- A column of length zero is refused in the base weight by `decompose`, and in the adapted weight by `mergeDecomposed` and `project`. Its direction is undefined.
- The gradient through the lengths is exact, so it matches central differences in the test suite.

## Depth

DEPTH DEEP. Three functions share one column normalization and its length rule, and `project` adds its gradient through the lengths. Deletion test: callers would repeat the normalization, and the magnitude would have no home.

## Grill Log

- **Q:** Why is each column normalized and not each row?
  **A:** Each output has one column of the weight. The magnitude is the size of one output, so the normalized unit must be the column. _Rejected:_ row normalization, which mixes the entries of different outputs. **RESOLVED**
- **Q:** Why does the magnitude start at the column lengths of the base weight?
  **A:** A new adapter then changes nothing, and its output equals the base output before any training. _Rejected:_ a magnitude of ones, which rescales every output at the start. **RESOLVED**
- **Q:** Why does `project` differentiate through the lengths?
  **A:** The lengths depend on `A` and `B`, so their gradient is part of the update. A length held constant gives the wrong gradient for both factors. _Rejected:_ a constant length, which is cheaper and wrong. **RESOLVED**

## Referenced by

[[test/Kit/PreferenceAdapterTest]]
