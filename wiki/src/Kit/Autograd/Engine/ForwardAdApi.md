---
type: module
path: "@root/src/Kit/Autograd/Engine/ForwardAdApi.pudu"
unit: autograd
tier: Engine
source: src/Kit/Autograd/Engine/ForwardAdApi.pudu
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, forward-mode, grad-mode, function-ctx, variable]
aliases: [ForwardAdApi]
---

# `Kit.Autograd.Engine.ForwardAdApi`

> `@Kit.Autograd.Engine.ForwardAdApi`: forward-mode dual level state, grad-mode and inference-mode controls, custom-function context, and variable wrappers.

## Purpose

Exposes portable value-oriented state records and lifecycle helpers for forward-mode dual nesting (`DualLevelState`), gradient and inference mode toggles (`GradModeState`), custom autograd function contexts (`FunctionCtx`), unpacked forward-mode dual tensors (`UnpackedDualTensor`), and tracked tensor wrappers (`Variable`).

## Interface

### Exports

- Types: `UnpackedDualTensor`, `DualLevelState`, `GradModeState`, `FunctionCtx`, `Variable`
- Dual level functions: `enterDualLevel`, `exitDualLevel`, `dualLevel`
- Grad mode functions: `enableGrad`, `inferenceMode`, `setGradEnabled`, `isGradEnabled`, `isInferenceModeEnabled`
- Function context functions: `newFunctionCtx`, `saveForBackward`, `markDirty`, `markNonDifferentiable`, `setMaterializeGrads`, `incrementVersion`
- Variable functions: `makeVariable`, `retainGrad`, `retainsGrad`

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `Kit.Autograd.Check.GradcheckApi` and autograd callers managing custom backward contexts and mode state.

## Negative Logic (Prohibited Paths)

- `exitDualLevel` refuses underflow when `depth <= 0` with `InvalidArgument`.
- `markDirty` and `markNonDifferentiable` refuse negative tensor indices with `OutOfBounds`.
- `retainGrad` refuses variables where `requiresGrad` is `false` with `InvalidArgument`.
- `setGradEnabled` and `enableGrad` never re-enable gradient recording while `inferenceMode` is active; `isGradEnabled` requires both `gradEnabled` and `!inferenceMode`.

## Grill Log

- **Q:** How should `inferenceMode` interact with `gradEnabled` in `GradModeState`?
  **A:** Enabling `inferenceMode` sets `inferenceMode = true` and `gradEnabled = false`; while `inferenceMode` is `true`, `setGradEnabled` and `enableGrad` keep `gradEnabled = false`, and `isGradEnabled` returns `state.gradEnabled && !state.inferenceMode`. _Rationale:_ inference mode is a strict no-recording boundary that cannot be silently overridden. **RESOLVED**
- **Q:** Should `markDirty` and `markNonDifferentiable` allow duplicate or negative indices?
  **A:** Refuse negative indices with `Error.OutOfBounds` and deduplicate positive indices when appending. _Rationale:_ preserves deterministic index sets and enforces boundary validation without supplying defaults. **RESOLVED**
- **Q:** How should `exitDualLevel` handle a zero depth?
  **A:** Return `Err(KitError)` with `Error.InvalidArgument` instead of clamping to zero. _Rationale:_ mismatched enter/exit pairs are caller bugs and must fail explicitly. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
- [[src/Kit/Autograd/Check/GradcheckApi]]
