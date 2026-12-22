---
type: module
path: "@root/src/Kit/Autograd/Engine/DualApi.pudu"
unit: autograd
tier: Engine
source: src/Kit/Autograd/Engine/DualApi.pudu
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, forward-mode, dual, jacobian, gradcheck]
aliases: [DualApi]
---

# `Kit.Autograd.Engine.DualApi`

> `@Kit.Autograd.Engine.DualApi`: dual tensor construction/unpacking, numerical and analytical Jacobians, and first-order `gradcheck`.

## Purpose

Exposes a clean user-facing API over `Kit.Autograd.Engine.Forward` and `Kit.Autograd.Engine.HigherOrder` for creating and unpacking dual tensors, computing finite-difference and forward-mode analytical Jacobians, and verifying analytical Jacobians against numerical differences.

## Interface

### Exports

- Types: `UnpackedDual`, `DualFn`
- Functions: `makeDual`, `unpackDual`, `getNumericalJacobian`, `getAnalyticalJacobian`, `gradcheck`

### Linkage

- **Requires:** `Kit.Autograd.Engine.Forward`, `Kit.Autograd.Engine.HigherOrder`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `makeDual` refuses mismatched primal and tangent shapes via `Forward.dual`.
- `getAnalyticalJacobian` refuses non-rank-1 or empty input tensors.
- `getNumericalJacobian` delegates to `HigherOrder.numericalJacobian`, so it divides by the step the dtype really took and refuses a step that rounds to zero.
- `gradcheck` refuses non-positive `eps` or negative tolerances (`atol`, `rtol`), and returns `Ok(false)` on shape mismatch or elementwise tolerance violation.
- A NaN setting is refused by the range check `!(eps > 0.0)`, which is true for NaN, so the call is refused instead of answered.

## Grill Log

- **Q:** How should `getAnalyticalJacobian` evaluate exact derivatives?
  **A:** Sweep unit basis vectors `e_j` through `Forward.jvp` to assemble each column of the `[m, n]` Jacobian matrix. _Rationale:_ reuses the exact dual arithmetic in `Forward` without duplicating derivative rules. **RESOLVED**
- **Q:** What tolerance criterion should `gradcheck` enforce?
  **A:** Elementwise `|num - ana| <= atol + rtol * |num|` across all Jacobian entries after verifying matching shapes. _Rationale:_ handles both near-zero and large-magnitude derivatives cleanly. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(eps > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(eps > 0.0)`, `!(atol >= 0.0)`, `!(rtol >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
- [[src/Kit/Autograd/Engine/HigherOrder]]
