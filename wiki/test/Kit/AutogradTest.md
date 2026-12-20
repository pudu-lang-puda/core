---
type: module
path: "@root/test/Kit/AutogradTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, test, qualification, autograd]
aliases: [AutogradTest, Kit.AutogradTest]
---

# AutogradTest

> `/** @Test.Autograd.Suite — gradients match hand-derived values and central differences, accumulate across uses, and differentiate again to any order */`

## Purpose

The autograd suite. It checks hand-derived gradients for broadcasting, shared uses, unreached inputs, gather repetition, pause, and unseeded backward refusal; it checks gradients against central differences over arithmetic, pointwise functions, matrix products including batches, normalization, GELU/SiLU, structural ops, and gathers.

## Interface

### Signatures

```pudu
module Kit.AutogradTest

type GradFacts = { broadcastLeft: Array[Float64], broadcastRight: Array[Float64], shared: Array[Float64], first: Float64, second: Float64, third: Float64, pausedNodes: Int, unreached: Array[Float64], gathered: Array[Float64], refused: Str }
type CheckFacts = { arithmetic: Bool, pointwise: Bool, product: Bool, batched: Bool, normalized: Bool, activations: Bool, structure: Bool, gather: Bool }

fn main() -> Int
```

### Governance

- Expectations are hand-computed constants in rule text: `broadcastLeft`, `broadcastRight`, `shared`, derivatives 12/12/6 of `x^3` at two, zero paused nodes, zero unreached gradients, gathered rows summing twice, and error code `AI0102`.
- Each gradient family has a named `Rules.check` inside `gradSchema` or `checkSchema`.
- `Gradcheck.check` supplies the numeric oracle with `STEP` and `TOLERANCE`.

### Linkage

- **Requires:** [[src/Kit/Autograd/Graph/Tape|Tape]], [[src/Kit/Autograd/Ops/Arith|Arith]], [[src/Kit/Autograd/Ops/Structure|Structure]], [[src/Kit/Autograd/Rules/Backward|Backward rules]], [[src/Kit/Autograd/Engine/Backward|Backward engine]], [[src/Kit/Autograd/Composite/Functions|Composite functions]], [[src/Kit/Autograd/Check/Gradcheck|Gradcheck]], [[src/Kit/Core/Types/DType|DType]], [[src/Kit/Tensor/Construct/Create|Create]], [[src/Kit/Tensor/Storage/Tensor|Tensor]], [[src/Kit/Core/Validation/Rules|Rules]].
- **Consumed by:** `pudu test test`.

## Algorithm

1. Builders record small programs on fresh tapes and read gradients or values.
2. `gradFacts` collects hand-derived gradients and error code; `gradSchema` checks each field through a named rule.
3. Subject functions for gradcheck are recorded once analytically and probed numerically in binary64.
4. `main` runs two `Test.that` entries, writes each failure to the error stream, and reports the suite result.

## Negative Logic (Prohibited Paths)

- Do NOT replace hand computations with recorded snapshots.
- Do NOT probe the relu kink with central differences; inputs are chosen away from it.
- Do NOT widen the gradcheck tolerance to mask a wrong rule.

## Edge Cases

- `pointwise` includes `log(x)` and `x^2.5`, so probes avoid zero and negative bases.
- `normalized` composes softmax and log-softmax; both shift by the row maximum.
- `structure` uses a transpose, reshape, row mean, and broadcast product to exercise dual ops.

## Depth

DEPTH DEEP. Two schemas cover the whole op table and the engine's accumulation and seeding rules. Deletion test: autograd rules would have no numeric oracle.

## Grill Log

- **Q:** Why include both hand-derived facts and central differences? **A:** Hand facts pin exact formulas and error codes; central differences catch transcription mistakes across families. _Rationale:_ each covers the other's blind spot. _Rejected:_ only gradcheck (slower and cannot assert error codes). **RESOLVED**
- **Q:** Why check pause by node count? **A:** A paused tape must record nothing; node count is the observable contract. _Rationale:_ values still compute correctly either way. _Rejected:_ testing paused values only. **RESOLVED**

## Variants

- Rejected: one monolithic subject; separate named subjects localize a failing family.

## Referenced by

[[test/Kit/_MOC|Test]] · [[src/Kit/Autograd/_MOC|Autograd]]
