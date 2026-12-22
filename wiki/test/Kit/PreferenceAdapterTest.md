---
type: test
path: "@root/test/Kit/PreferenceAdapterTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, losses, peft, adapters, gradient-check]
---

# PreferenceAdapterTest

Qualification suite for the preference losses, the LoRA scaling rules, the weight-decomposed adapter, and the prompt prefix. Each value must match a reference computed apart from the package. Each gradient must match central differences. Undefined settings and mismatched shapes must be refused by name. The file holds one suite, `PreferenceAdapter`, whose cases run on small tensors built in the test. A case passes when a `Rules` schema accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds, and an error when the claim cannot be run. The reference values are written out in the test as plain numbers, computed apart from the package with at least fifty decimal digits.

A value matches when its difference from the reference is at most `1e-12 * (1 + |expected|)`. A loss gradient matches its central difference within `1e-5`, with a step of `1e-7` on each element of each differentiated input. The gradients of `project` and `prepend` use a step of `1e-6` and a tolerance of `1e-6`, relative to `max(1, |numeric|)`.

## Claims

| Group | Check |
| ----- | ----- |
| Losses | `direct`, `identity`, `oddsRatio`, `contrastive`, and `prospect` equal their reference means on fixed inputs |
| Losses | `oddsRatio` with a rejected answer at log-probability minus `1e-9` equals its reference, which keeps its digits |
| Gradients | The gradient of each preference loss with respect to each differentiated input equals its central difference |
| Gradients | The gradient of `project` with respect to the input, the base weight, `a`, `b`, and `magnitude` equals its central difference |
| Gradients | The gradient of `prepend` with respect to the prefix and the embeddings equals its central difference |
| Scaling | At rank sixteen with alpha 8, the scale is 0.5 under `PerRank` and 2.0 under `PerRootRank`, on the config, on an attached adapter, and on a reloaded one |
| Decomposed | A new decomposed adapter has the column lengths of the base weight as magnitude, and its merged weight equals the base weight |
| Decomposed | The merged weight equals its reference, and `project` on the identity equals the same reference |
| Prefix | `create` draws a `[64, 64]` `Float32` parameter whose mean square over 4096 values is within `0.00004` of `0.0004` |
| Prefix | `prepend` puts the prefix rows before each example's time axis, and `withoutPrefix` returns the embeddings unchanged |

## Refusals

`accepted()` runs each call below. Each call must be refused with the error kind shown. A call that is not refused is listed as `accepted:` with its name.

| Call | Error kind |
| ---- | ---------- |
| `direct` with `beta` of zero | `InvalidArgument` |
| `identity` with `beta` of NaN | `InvalidArgument` |
| `direct` with pairs of unequal shapes | `ShapeMismatch` |
| `identity` with a reference of unequal shapes | `ShapeMismatch` |
| `contrastive` with empty inputs | `ShapeMismatch` |
| `oddsRatio` with a chosen log-probability of zero | `InvalidArgument` |
| `contrastive` with a negative margin | `InvalidArgument` |
| `prospect` with a negative divergence | `InvalidArgument` |
| `prospect` with a negative gain | `InvalidArgument` |
| `prospect` with an infinite loss weight | `InvalidArgument` |
| `prospect` with two judgements for three answers | `ShapeMismatch` |
| `prospect` with empty inputs | `ShapeMismatch` |
| `decompose` with factors that do not fit the weight | `ShapeMismatch` |
| `decompose` with a zero-length base column | `InvalidArgument` |
| `mergeDecomposed` with a magnitude of the wrong length | `ShapeMismatch` |
| `create` with `length` of zero | `InvalidArgument` |
| `prepend` with an embedding of another width | `ShapeMismatch` |
| `withoutPrefix` with `length` equal to the time extent | `InvalidArgument` |

## Scope

- The preference losses are in [[src/Kit/Nn/Losses/Preference]].
- The scaling rules and the stored alpha are in [[src/Kit/Peft/Config/Lora]] and [[src/Kit/Peft/Adapters/Lora]].
- The weight-decomposed adapter is in [[src/Kit/Peft/Adapters/Decomposed]].
- The prompt prefix is in [[src/Kit/Peft/Adapters/Prefix]].

## Grill Log

- **Q:** Why do the references come from a separate calculation?
  **A:** A reference computed by the code under test would share its formulas, including any error in them. _Rationale:_ the claim is that the stable forms give the defined values. _Rejected:_ comparing the loss with a second run of the same code. **RESOLVED**
- **Q:** Why are gradients checked by central differences and not by a second tape run?
  **A:** A second tape run would use the same backward rules. Central differences use only the forward values, so they check the rules independently. _Rejected:_ comparing two tape runs. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
