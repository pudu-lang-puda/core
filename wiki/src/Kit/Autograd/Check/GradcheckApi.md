---
type: module
path: "@root/src/Kit/Autograd/Check/GradcheckApi.pudu"
unit: autograd
tier: Check
source: src/Kit/Autograd/Check/GradcheckApi.pudu
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, check, gradcheck, jacobian, once-differentiable]
aliases: [GradcheckApi]
---

# `Kit.Autograd.Check.GradcheckApi`

> `@Kit.Autograd.Check.GradcheckApi`: structured gradcheck diagnostics, arbitrary-shape numerical Jacobians, and single-backward context guards.

## Purpose

Extends the `Check` tier with a structured `GradcheckError` diagnostic record, a central-difference numerical Jacobian helper (`getNumericalJacobianWrtSpecificInput`) supporting arbitrary-rank input and output tensors, and `onceDifferentiable` to guard custom backward functions against repeated invocation on the same `FunctionCtx`.

## Interface

### Exports

- Types: `GradcheckError`
- Functions: `getNumericalJacobianWrtSpecificInput`, `onceDifferentiable`

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Autograd.Engine.ForwardAdApi`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `getNumericalJacobianWrtSpecificInput` refuses non-positive or NaN `eps` with `InvalidArgument`, refuses empty input or output tensors with `InvalidArgument`, and refuses output element count drift across perturbations with `ShapeMismatch`.
- `onceDifferentiable` refuses any invocation where `ctx.version > 0` with `UnsupportedOperation` so a single-backward context cannot be differentiated twice.

## Grill Log

- **Q:** How should `getNumericalJacobianWrtSpecificInput` handle multi-dimensional inputs and outputs?
  **A:** Flatten perturbations over all `inNumel` elements while preserving `input.shape` and `input.dtype` on every call to `f`, and collect the flattened `outNumel` differences into a `[outNumel, inNumel]` `Float64` Jacobian matrix. _Rationale:_ preserves the exact tensor shape contract of `f` while returning a canonical 2D Jacobian matrix. **RESOLVED**
- **Q:** How should `onceDifferentiable` enforce single-backward semantics in a pure value-based language?
  **A:** Inspect `ctx.version`: if `ctx.version > 0`, fail with `Error.UnsupportedOperation`; otherwise execute the backward callback and return `(ForwardAdApi.incrementVersion(ctx), gradInput)` so any subsequent call with the returned context is rejected. _Rationale:_ enforces single-use backward semantics without hidden mutable global state. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
