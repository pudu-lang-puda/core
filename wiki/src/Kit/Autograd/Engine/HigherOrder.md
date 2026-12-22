---
type: module
unit: autograd
tier: Engine
source: src/Kit/Autograd/Engine/HigherOrder.pudu
---

# `Kit.Autograd.Engine.HigherOrder`

Higher-order differentiation operators computed exactly from the tape: `jacobian`, `hessian`, `hvp`, `vhp`, and `vjp`, plus the finite-difference reference `numericalJacobian` and the check `gradgradcheck`.

## Purpose

Every operator here differentiates a function written with recorded operations. The derivatives come from backward walks over the tape, so they are exact up to rounding and take no step size. Central differences remain for two jobs only: `numericalJacobian` as an independent reference, and `gradgradcheck`, which compares the exact Hessian with differences of the exact gradient.

## Interface

### Signatures

```pudu
export type TapeFn = Attempt[(Tape, Var)]
export type VectorFn = AttemptOn[Tensor]

export fn jacobian(f: TapeFn, x: &Tensor) -> Fallible[Tensor]
export fn hessian(f: TapeFn, x: &Tensor) -> Fallible[Tensor]
export fn hvp(f: TapeFn, x: &Tensor, v: &Tensor) -> Fallible[Tensor]
export fn vhp(f: TapeFn, x: &Tensor, v: &Tensor) -> Fallible[Tensor]
export fn vjp(f: TapeFn, x: &Tensor, v: &Tensor) -> Fallible[Tensor]
export fn numericalJacobian(f: VectorFn, x: &Tensor, eps: Float64) -> Fallible[Tensor]
export fn gradgradcheck(f: TapeFn, x: &Tensor, eps: Float64, tol: Float64) -> Fallible[Bool]
```

### Governance

- `jacobian(f, x)` runs one backward walk per output element and answers a matrix shaped `[outputs, inputs]`.
- `hessian(f, x)` requires a scalar output. It runs one backward walk over the recorded gradient for each input, so the second derivatives are exact.
- `hvp(f, x, v)` and `vhp(f, x, v)` answer the product with the direction `v` in two walks, without forming the Hessian. `vhp` is the same product, since the Hessian is symmetric.
- `vjp(f, x, v)` answers the vector-Jacobian product in one walk, with the weighting `v` shaped like the output.
- `numericalJacobian` uses central differences. It divides by the step the dtype really took, that is the difference between the stored values of `x + eps` and `x - eps`, not by `eps`. A step that rounds to zero in the dtype is refused.
- `gradgradcheck(f, x, eps, tol)` compares the exact Hessian with central differences of the exact gradient, and answers whether every entry agrees within `tol`.
- `ScalarFn` is removed. A scalar function is a `TapeFn` whose output has one element.

### Linkage

- **Requires:** [[Tape]], [[Backward engine]], [[Callback]] (`TryTransform`, `TryProjection`), [[Tensor]], `Kit.Core.Types.DType`, `Kit.Core.Errors.Error`.
- **Consumed by:** [[DualApi]] (`getNumericalJacobian`), [[test/Kit/HigherOrderTest]].

## Algorithm

1. Each operator records `f` on a fresh tape with `x` as a tracked leaf.
2. `jacobian` walks backward once for each output element, seeding that element with one and the rest with zero, and stacks the input gradients as rows.
3. `hessian` takes the gradient of the scalar output with a recorded walk, then walks again over that recorded gradient for each input, which gives one row of the Hessian per walk.
4. `hvp` and `vhp` run the second walk seeded with `v` instead of forming every row. `vjp` is the first walk seeded with `v`.
5. `numericalJacobian` evaluates `f` at `x + eps` and `x - eps` in the dtype of `x`, measures the step actually taken from the stored values, and divides the difference by that measured step.
6. `gradgradcheck` evaluates the exact gradient at `x + eps` and `x - eps`, takes central differences of those gradients, and compares each entry with the exact Hessian.

## Negative Logic (Prohibited Paths)

- Do NOT form a Hessian with finite differences in an operator that is meant to be exact. Differences lose digits and belong to the checks only.
- Do NOT divide a difference by the nominal `eps` when the dtype rounded the step. Divide by the step that was taken.
- Do NOT accept a `hessian` of a vector function or an `hvp` with a direction whose length differs from the input.

## Edge Cases

- A linear function has a zero Hessian, and its `hvp` and `hessian` answer exact zeros.
- Float32 input is evaluated in float32 for the values, and the exact operators stay accurate to that precision. `numericalJacobian` refuses a step that rounds away in float32 instead of answering zero.
- A `vjp` weighting of the wrong length is refused.

## Depth

DEPTH DEEP. Exact higher derivatives are one walk pattern applied to the tape, so the operators differ only in seeding and stacking. Deletion test: each caller would repeat the two-walk construction and the step bookkeeping.

## Grill Log

- **Q:** Why are the derivatives exact instead of central differences? **A:** Differences lose about half the digits at each order, and for float32 the step can round away, which returns zero. _Rationale:_ the tape already holds the derivative rules, so the walks are exact up to rounding and need no step. _Rejected:_ differences as the default, kept only as a reference and a check. **RESOLVED**
- **Q:** Why keep central differences at all? **A:** An independent reference catches a wrong rule that the tape would repeat. _Rationale:_ `numericalJacobian` and `gradgradcheck` test the exact path against a path that shares no rule with it. _Rejected:_ removing them and trusting the rules. **RESOLVED**

## Variants

- Rejected: a step-size parameter on the exact operators. Nothing in the exact path needs a step, so the parameter would only add a way to answer a wrong value.

## Referenced by

- [[src/Kit/Autograd/_MOC]]
- [[src/Kit/Autograd/Engine/DualApi]]
- [[test/Kit/HigherOrderTest]]
