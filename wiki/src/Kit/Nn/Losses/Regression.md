---
type: module
path: "@root/src/Kit/Nn/Losses/Regression.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, losses, regression]
aliases: [Regression losses, Kit.Nn.Losses.Regression]
---

# Regression

> `@Kit.Nn.Losses.Regression`: mean squared error, mean absolute error, and Huber loss over recorded operations.

## Purpose

Provides differentiable scalar regression losses. Every loss is composed of recorded autograd operations and answers the extended tape beside a rank-zero loss variable, so gradients flow to both prediction and target.

## Interface

### Signatures

```pudu
export fn mse(tape: &Tape, prediction: &Var, target: &Var) -> Result[(Tape, Var), KitError]
export fn mae(tape: &Tape, prediction: &Var, target: &Var) -> Result[(Tape, Var), KitError]
export fn huber(tape: &Tape, prediction: &Var, target: &Var, delta: Float64) -> Result[(Tape, Var), KitError]
```

### Governance

- `mse` is the mean of `(prediction - target)^2`.
- `mae` is the mean of `|prediction - target|`; the sign is a constant variable derived from the difference, so its derivative is exact almost everywhere.
- `huber` is the mean of `0.5 d^2` where `|d| <= delta` and `delta (|d| - 0.5 delta)` elsewhere; `delta` must be positive (`InvalidArgument` otherwise).
- All three return a scalar over every element, and shape agreement is enforced by autograd addition/subtraction.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Elementwise]], [[Tensor]], [[Create]], [[Error]].
- **Consumed by:** training loops and [[Kit.NnTest]].

## Algorithm

1. `mse`: subtract target from prediction, multiply the difference by itself, take the mean through `Structure.mean`.
2. `mae`: subtract, build a constant sign tensor from elementwise comparisons plus minus minus, multiply difference by sign, take the mean.
3. `huber`: validate `delta > 0`; subtract, take absolute value, compare against a scalar `delta` to build a constant mask of one/zero, compute quadratic `0.5 d^2` and linear `delta (|d| - 0.5 delta)`, select with `mask * quadratic + (1 - mask) * linear`, and take the mean.

## Negative Logic (Prohibited Paths)

- Do NOT use raw tensor arithmetic inside these losses; gradients must stay on the tape.
- Do NOT allow a non-positive Huber delta.
- Do NOT detach the prediction side.

## Edge Cases

- `mae` has subgradient zero at exact equality because the sign mask is computed with strict comparisons.
- `huber` at `|d| = delta` selects the quadratic branch; the two branches agree there.
- Empty tensors fail through `Structure.mean` refusing an empty extent.

## Depth

DEPTH MODERATE. The losses share the absolute-value construction and piecewise-mask pattern. Deletion test: sign masks and constant selection would be repeated in metrics and losses.

## Grill Log

- **Q:** Why build absolute value from a constant sign instead of a new op? **A:** The derivative of absolute value is the sign; a constant mask gives the exact almost-everywhere gradient without extending the op table. _Rationale:_ keeps autograd small and second derivatives of MAE zero where defined. _Rejected:_ adding an `Abs` op and rule. **RESOLVED**
- **Q:** Why a masked sum for Huber instead of branching per element? **A:** Elementwise branch selection expressed on the tape composes with arbitrary shapes. _Rationale:_ no host loops over tensor elements and gradients stay recorded. _Rejected:_ host-side element loops. **RESOLVED**

## Variants

- Rejected: separate loss modules; these are pure functions over taped variables.

## Referenced by

[[Kit.NnTest]] · [[src/Kit/Nn/_MOC|Nn]]
