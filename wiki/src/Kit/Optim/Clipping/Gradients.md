---
type: module
path: "@root/src/Kit/Optim/Clipping/Gradients.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, optim, clipping, gradients]
aliases: [Gradients, Kit.Optim.Clipping.Gradients]
---

# Gradients

> `@Kit.Optim.Clipping.Gradients`: global-norm, per-tensor-norm, and element-value gradient clipping over a gradient store.

## Purpose

Bounds gradients before an optimizer step. A closed `Mode` enum keys a const table of clipper functions; every clipper walks a gradient store, skips frozen entries, returns a new store with the same order and flags, and reports the measured norm or magnitude before clipping. `Clip` implements `HasValidator` over a private schema, checked before clipping.

## Interface

### Signatures

```pudu
export type Mode = | GlobalNorm | PerTensorNorm | Value
export type Clip = { mode: Mode, threshold: Float64 }
export type Invocation = { grads: Store, clip: Clip }
export type Clipper = Mapper[Invocation, Result[(Store, Float64), KitError]]

export const ALL: Array[Mode]
export fn globalNorm(threshold: Float64) -> Clip
export fn perTensorNorm(threshold: Float64) -> Clip
export fn value(threshold: Float64) -> Clip
export fn validateClip(clip: &Clip) -> Validation.ValidationResult
export fn checkedClip(clip: Clip) -> Result[Clip, KitError]
export fn clip(grads: &Store, clip: &Clip) -> Result[(Store, Float64), KitError]
```

### Governance

- `threshold` must be finite and positive (rule code `OPT0201`).
- `clipValidator` is private and returned by `impl HasValidator for Clip`; `validateClip` delegates to Provider `validate`, `checkedClip` enforces `clipValidator` with `Rules.enforce`, and `clip` validates through `checkedClip`.
- `GlobalNorm`: compute the Euclidean norm of all trainable gradient entries together; if it exceeds `threshold`, scale every trainable tensor by `threshold / total`; answer the pre-clip norm.
- `PerTensorNorm`: for each trainable tensor compute its Euclidean norm; scale a tensor by `threshold / norm` when its norm exceeds `threshold`; answer the largest pre-clip tensor norm.
- `Value`: clamp every trainable element to `[-threshold, threshold]`; answer the largest pre-clip absolute value.
- Frozen entries are copied unchanged and excluded from measurements; an empty trainable set answers norm zero and an unchanged store.
- Scaling and clamping preserve each tensor's shape and dtype through `Tensors.fromValues` or scalar elementwise multiplication.

### Linkage

- **Requires:** [[Store]], [[Tensor]], [[Elementwise]], [[Rules]] (`schema`, `check`, `enforce`), [[src/Kit/Core/Validation/Provider|Provider]] (`HasValidator`, `validate`), [[Callback]] (`Mapper`), [[Error]], validation result and validator.
- **Consumed by:** training loops, [[Optimizers]], tests.

## Algorithm

1. `impl HasValidator for Clip` returns `clipValidator()`. `validateClip` calls Provider `validate(setting)`; `checkedClip` calls `Rules.enforce` over `clipValidator`.
2. `clip` calls `checkedClip(*limit)`, looks up the accepted mode in `CLIPPERS`, and invokes the clipper with `Invocation{grads: *grads, clip: accepted}`.
3. `clipGlobal` walks trainable names, accumulates the sum of squared values in binary64, takes the square root, computes `factor = threshold / norm` when the norm exceeds threshold else one, and replaces each trainable tensor scaled by the factor.
4. `clipPerTensor` walks trainable names, computes each norm, tracks the largest, and replaces tensors whose norm exceeds threshold with the scaled tensor.
5. `clipValue` walks trainable names, tracks the largest absolute element, and replaces each trainable tensor with elements clamped to the threshold.

## Negative Logic (Prohibited Paths)

- Do NOT clip frozen entries or count them in the norm.
- Do NOT mutate stores in place; build new stores through `Store.replace`.
- Do NOT divide by a zero norm; the factor applies only when the norm exceeds a positive threshold.
- Do NOT lose order or frozen flags when rebuilding the store.
- Do NOT call `Validator.validate` directly; `validateClip` delegates to Provider and `checkedClip` enforces the private schema.

## Edge Cases

- A gradient equal to the threshold is not scaled; only strictly larger norms scale.
- A tensor with zero elements contributes zero to norms and has no value to clamp.
- `Value` with a non-finite input element maps through `F.clamp`; callers normally validate gradients before clipping.
- A store containing only frozen names leaves every tensor unchanged with reported measure zero.

## Depth

DEPTH MODERATE. Mode dispatch, measurements, and store reconstruction live here. Deletion test: optimizers and training loops would each rebuild norm and clamp walks with different frozen rules.

## Grill Log

- **Q:** Why return the pre-clip measure beside the clipped store? **A:** Training diagnostics log gradient norms and clipping frequency. _Rationale:_ the measurement already happens in the walk, and re-reading the clipped store would lose it. _Rejected:_ returning only the clipped store. **RESOLVED**
- **Q:** Why skip frozen entries? **A:** Frozen tensors are buffers or excluded parameters whose gradients are not applied. _Rationale:_ including them would let a buffer gradient shrink the global factor. _Rejected:_ clipping every entry in the store. **RESOLVED**

## Variants

- Rejected: adaptive or unit-norm clipping; three standard modes cover the specification.

## Referenced by

[[Optimizers]] · [[src/Kit/Core/Validation/Provider|Provider]] · [[Kit.OptimTest]]
