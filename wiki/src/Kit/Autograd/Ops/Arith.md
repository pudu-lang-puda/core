---
type: module
path: "@root/src/Kit/Autograd/Ops/Arith.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, ops, arithmetic]
aliases: [Arith, Kit.Autograd.Ops.Arith]
---

# Arith

> `@Kit.Autograd.Ops.Arith`: differentiable pointwise arithmetic and activations.

## Purpose

Wraps the elementwise tensor kernels as taped operations. Binary operations broadcast; each call computes the value with the reference kernels, records one node, and answers the next tape beside the result variable. Unary pointwise functions share one recorded path.

## Interface

### Signatures

```pudu
export fn add(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn subtract(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn multiply(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn divide(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn negate(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn scale(tape: &Tape, input: &Var, factor: Float64) -> Result[(Tape, Var), KitError]
export fn shift(tape: &Tape, input: &Var, offset: Float64) -> Result[(Tape, Var), KitError]
export fn power(tape: &Tape, input: &Var, exponent: Float64) -> Result[(Tape, Var), KitError]
export fn exp(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn log(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn tanh(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn sigmoid(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn relu(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn positiveMask(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
```

### Governance

- Values come from [[Elementwise]]; this module records no arithmetic of its own.
- Scalar parameters of `scale`, `shift`, and `power` are stored in `Params.scalar` so the backward rule reads them from the node.
- `positiveMask` answers a constant variable of ones and zeros, so the rectifier's backward multiplies by a constant slope.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[Elementwise]], [[Create]], [[Tensor]].
- **Consumed by:** [[Structure]], [[Backward]], [[Composite functions]], [[Backward engine]], and the neural layers and losses built on recorded operations.

## Algorithm

1. Binary operations call `Elementwise.binary` with the matching `Binary` kind and record the resulting tensor with `Tape.record`.
2. Scalar operations apply `Elementwise.withScalar` or `unary`, carry the scalar in `Params`, and record.
3. `power` records the base tensor and exponent scalar; the exponent is not a differentiable input.

## Negative Logic (Prohibited Paths)

- Do NOT compute operations directly from `Lanes` in this module; the reference kernels own values.
- Do NOT record a node for `positiveMask`; the mask is a constant.
- Do NOT allow a binary op to bypass broadcasting; `Elementwise.binary` owns shape agreement.

## Edge Cases

- Division follows IEEE semantics; division by zero yields infinity or NaN rather than an error.
- `power` with a negative base and fractional exponent yields NaN through the reference kernel.
- `relu` has subgradient zero at zero, expressed by the strict `Greater` comparison in `positiveMask`.

## Depth

DEPTH MODERATE. Each function is one kernel call and one record; the value of the module is that no caller touches the tape directly.

## Grill Log

- **Q:** Why not put scalar-parameter operations into `Params` as variables? **A:** Scalars are constants by contract; gradients with respect to them are not tracked. _Rationale:_ keeps the op set small and second derivatives exact for the tensor inputs. _Rejected:_ a general scalar variable input. **RESOLVED**
- **Q:** Why compute `relu`'s slope from a constant mask? **A:** The mask is piecewise constant and should not itself be differentiated. _Rationale:_ a second derivative through a comparison is undefined; detaching the mask yields the right zero second derivative almost everywhere. _Rejected:_ recording the comparison as a node. **RESOLVED**

## Variants

- Rejected: separate recorded wrappers per activation in this module; pointwise helpers share one path and activations dispatch through `Elementwise`'s `Unary` table.

## Referenced by

[[Structure]] · [[Backward]] · [[Backward engine]] · [[Composite functions]]
