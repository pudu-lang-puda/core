---
type: module
path: "@root/src/Kit/Autograd/Engine/Forward.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, forward-mode, jvp, dual]
aliases: [Forward, JVP, Dual]
---

# Forward

> `@Kit.Autograd.Engine.Forward`: forward-mode automatic differentiation via dual tensors and Jacobian-vector products (JVP).

## Purpose

Computes exact directional derivatives (Jacobian-vector products) in a single forward pass using dual tensor pairs `(primal, tangent)`. Complements reverse-mode differentiation when inputs are fewer than outputs or for Hessian-vector products.

## Interface

### Signatures

```pudu
export type Dual = { primal: Tensor, tangent: Tensor }
export fn dual(primal: Tensor, tangent: Tensor) -> Result[Dual, KitError]
export fn constant(primal: Tensor) -> Result[Dual, KitError]
export fn add(a: &Dual, b: &Dual) -> Result[Dual, KitError]
export fn sub(a: &Dual, b: &Dual) -> Result[Dual, KitError]
export fn mul(a: &Dual, b: &Dual) -> Result[Dual, KitError]
export fn div(a: &Dual, b: &Dual) -> Result[Dual, KitError]
export fn exp(x: &Dual) -> Result[Dual, KitError]
export fn log(x: &Dual) -> Result[Dual, KitError]
export fn tanh(x: &Dual) -> Result[Dual, KitError]
export fn sigmoid(x: &Dual) -> Result[Dual, KitError]
export fn matmul(a: &Dual, b: &Dual) -> Result[Dual, KitError]
export fn sum(x: &Dual) -> Result[Dual, KitError]
export fn jvp(f: Mapper[Dual, Result[Dual, KitError]], primal: Tensor, tangent: Tensor) -> Result[Dual, KitError]
```

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Ops.Elementwise`, `Kit.Tensor.Ops.Linalg`, `Kit.Tensor.Ops.Reduce`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `test/Kit/AutogradTest`.

## Algorithm

Each dual operation propagates `(f(x), df/dx * dx)` using exact analytical tangent rules (`add`, `sub`, product rule for `mul` and `matmul`, quotient rule for `div`, chain rule for `exp`, `log`, `tanh`, `sigmoid`, linearity for `sum`).

## Negative Logic (Prohibited Paths)

- Refuse mismatched primal/tangent shapes on `dual` construction with `ShapeMismatch`.

## Depth

DEPTH DEEP. Zero-tape single-pass forward-mode differentiation.

## Grill Log

- **Q:** Should `Dual` enforce `primal.shape == tangent.shape` on creation?
  **A:** Yes; mismatched shapes fail immediately in `dual(...)`. _Rationale:_ prevents silent broadcast corruption in tangents. _Rejected:_ unchecked struct construction only. **RESOLVED**

## Referenced by

[[src/Kit/Autograd/_MOC]] · [[test/Kit/AutogradTest]]
