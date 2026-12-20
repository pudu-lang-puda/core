---
type: module
path: "@root/src/Kit/Autograd/Composite/Functions.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, composite, normalization]
aliases: [Composite functions, Kit.Autograd.Composite.Functions]
---

# Composite functions

> `@Kit.Autograd.Composite.Functions`: differentiable functions built only from recorded operations.

## Purpose

Provides numerically stabilized normalization and activation functions that own no backward rules. Their gradients come from the recorded operations they are made of, so they are differentiable to any order. Stabilizing shifts such as the row maximum are taken as constants, leaving the value and gradient unchanged.

## Interface

### Signatures

```pudu
export fn logSumExp(tape: &Tape, input: &Var, axis: Int, keep: Bool) -> Result[(Tape, Var), KitError]
export fn logSoftmax(tape: &Tape, input: &Var, axis: Int) -> Result[(Tape, Var), KitError]
export fn softmax(tape: &Tape, input: &Var, axis: Int) -> Result[(Tape, Var), KitError]
export fn silu(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn gelu(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
```

### Governance

- Every function is a composition of [[Arith]] and [[Structure]] operations; no new `Op` is recorded.
- `logSumExp` subtracts the axis maximum as a constant before exponentiating and adds it back after the logarithm; `keep` controls whether the reduced axis stays.
- `logSoftmax` is `x - logSumExp(x)` with the logarithm kept; `softmax` exponentiates the log-softmax.
- `gelu` is the tanh approximation with the documented constants; `silu` is `x * sigmoid(x)`.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Reduce]], [[Shape]], [[Tensor]].
- **Consumed by:** neural attention, norms, activations, and losses; the autograd test suite.

## Algorithm

1. `logSumExp` normalizes the axis, takes the maximum along it keeping the axis as a constant, subtracts it, exponentiates, sums along the axis with `keep` true, logs, adds the constant peak, and reshapes to the reduced shape when `keep` is false.
2. `logSoftmax` subtracts the kept `logSumExp` from the input.
3. `softmax` exponentiates `logSoftmax`.
4. `silu` multiplies input by sigmoid.
5. `gelu` computes `x^3`, scales by the cubic coefficient, adds `x`, scales by the GELU scale, applies tanh, shifts by one, multiplies by `x`, and scales by one half.

## Negative Logic (Prohibited Paths)

- Do NOT add a dedicated op or rule for these functions; composing keeps backward coverage automatic.
- Do NOT record the maximum shift; it is a constant and must not add gradient paths through argmax.
- Do NOT implement softmax as exp divided by sum without the maximum shift; overflow would corrupt results.

## Edge Cases

- An empty axis in `logSumExp` still follows reduction rules: the maximum fails with `InvalidArgument`.
- `logSoftmax` along a negative axis resolves the axis through `Shape.normalizeAxis`.
- `gelu` and `silu` accept any shape; they are elementwise.

## Depth

DEPTH MODERATE. Five formulas over existing ops. Deletion test: normalization would be re-derived in attention and losses with inconsistent stability rules.

## Grill Log

- **Q:** Why keep stabilization constants out of the tape? **A:** The shift depends only on values and has zero derivative contribution by cancellation. _Rationale:_ detaching the maximum avoids recording argmax paths and keeps gradients exact for the shifted formulation. _Rejected:_ making the maximum a tracked leaf. **RESOLVED**
- **Q:** Why implement softmax through log-softmax? **A:** One stable path yields both functions. _Rationale:_ gradients and values agree and no second log-sum-exp formula can drift. _Rejected:_ two independent formulas. **RESOLVED**

## Variants

- Rejected: separate pointwise `gelu` and `silu` ops in [[Op]]; existing elementwise kernels remain available for raw tensors and the recorded compositions cover gradients.

## Referenced by

[[Kit.AutogradTest]] · `Kit.Nn.Losses` · `Kit.Nn.Layers` · `Kit.Nn.Attention`
