---
type: module
path: "@root/src/Kit/Autograd/Engine/TensorHooks.pudu"
unit: autograd
tier: Engine
source: src/Kit/Autograd/Engine/TensorHooks.pudu
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, hooks, backward, profiling]
aliases: [TensorHooks]
---

# `Kit.Autograd.Engine.TensorHooks`

> `@Kit.Autograd.Engine.TensorHooks`: post-accumulate gradient hook registry, native backward kernel descriptors, and timing summary formatting.

## Purpose

Provides an immutable, value-semantic registry for post-accumulate gradient hooks keyed by variable identifier (`PostAccumulateHookRegistry`, `PostAccumulateHookHandle`, `PostAccumulateGradHook`), a serializable descriptor for native backward kernels (`BackwardCFunction`), and a compact timing summary record and formatter (`FormattedTimesMixin`, `formatTimes`).

## Interface

### Exports

- Types: `PostAccumulateGradHook`, `PostAccumulateHookHandle`, `PostAccumulateHookRegistry`, `BackwardCFunction`, `FormattedTimesMixin`
- Functions: `emptyPostAccumulateRegistry`, `registerPostAccumulateGradHook`, `runPostAccumulateGradHooks`, `formatTimes`

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** Autograd engine callers managing post-accumulation gradient hooks, native backward kernel metadata, and timing summaries.

## Negative Logic (Prohibited Paths)

- `runPostAccumulateGradHooks` short-circuits on the first hook returning `Err(KitError)` and never invokes subsequent hooks after a failure.
- `PostAccumulateGradHook` uses `Kit.Core.Functions.Callback.TryTransform[Tensor, KitError]` rather than an inline function type.
- This module lives in the `Engine` tier and never imports `Check` or `Composite`.

## Grill Log

- **Q:** How should multiple post-accumulate hooks registered on the same `varId` execute?
  **A:** Execute all hooks matching `varId` in FIFO registration order, threading the transformed `Tensor` from each hook into the next and short-circuiting on the first `Err(KitError)`. _Rationale:_ matches deterministic functional composition and allows multiple independent observers or gradient clippers on the same variable without overwriting prior registrations. **RESOLVED**
- **Q:** Should `PostAccumulateHookHandle` carry both a registration id and the target `varId`?
  **A:** Yes: `{ id: Int, varId: Int }` deriving `Show, Ord, Encode, Decode`, where `id` is assigned monotonically from `registry.nextId`. _Rationale:_ uniquely identifies each registration even when multiple hooks target the same variable. **RESOLVED**
- **Q:** How should `formatTimes` render microsecond durations without floating-point formatting drift?
  **A:** Use pure integer scaling: `< 1000` renders as `<n>us`, `< 1000000` renders as `<ms>.<pad3(rem)>ms`, and `>= 1000000` renders as `<s>.<pad3(rem)>s`, formatted as `"cpu=<cpu>, device=<device>, count=<count>"`. _Rationale:_ deterministic across platforms with zero floating-point rounding ambiguity. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
