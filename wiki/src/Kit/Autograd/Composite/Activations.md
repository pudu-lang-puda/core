---
type: module
path: "@root/src/Kit/Autograd/Composite/Activations.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, composite, activations]
aliases: [Activations, Kit.Autograd.Composite.Activations]
---

# Activations

> `@Kit.Autograd.Composite.Activations`: leaky ReLU, ELU, hard tanh, and Mish, built only from recorded operations.

## Purpose

Provides activation functions that own no operation kind and no backward rule. Each one is an expression in [[Arith]], [[Smooth]], and [[Select]], so its gradients come from those modules and are differentiable to any order where the function is.

## Interface

### Signatures

```pudu
export fn leakyRelu(tape: &Tape, input: &Var, slope: Float64) -> Result[(Tape, Var), KitError]
export fn elu(tape: &Tape, input: &Var, alpha: Float64) -> Result[(Tape, Var), KitError]
export fn hardtanh(tape: &Tape, input: &Var, low: Float64, high: Float64) -> Result[(Tape, Var), KitError]
export fn mish(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
```

### Governance

- `leakyRelu(x, s)` is `choose(x > 0, x, s * x)`. The mask comes from [[Select]] `holds`, so it is a constant `Bool` variable.
- `elu(x, a)` is `choose(x > 0, x, a * (exp(z) - 1))`, where `z` is `x` with its positive elements replaced by zero. The bounding step is part of the definition; see the algorithm below.
- `hardtanh(x, lo, hi)` is [[Select]] `clamp(x, lo, hi)`.
- `mish(x)` is `x * tanh(softplus(x))`, with `softplus` from [[Smooth]].
- No function records an operation kind of its own.

### Derivative Behaviour

- Where the input is zero, the non-positive branch is taken. The first derivative of `leakyRelu` at zero is the slope `s`, and that of `elu` at zero is `alpha`. The right-hand derivative of `elu` at zero is 1, so for `alpha` other than 1 the function has a corner there.
- `hardtanh` is flat outside its bounds and has slope 1 inside. At both bounds the gradient passes, as [[Select]] states.
- Away from the kinks, the second derivative of `leakyRelu` and `hardtanh` is zero. The second derivative of `elu` is `alpha * exp(x)` for `x < 0`, and zero for `x > 0`.
- `mish` is smooth everywhere, and every derivative is exact because its parts are.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Smooth]], [[Select]], [[Create]], [[Elementwise]], [[Error]]
- **Consumed by:** the neural activation layers; the autograd test suite

## Algorithm

1. `leakyRelu` takes the positive mask, scales the input by the slope, and selects the input where the mask holds.
2. `elu` takes the positive mask and selects `z`: zero where the mask holds, the input elsewhere. It computes `exp(z) - 1`, scales it by `alpha`, and selects the input where the mask holds.
3. `hardtanh` calls `clamp`.
4. `mish` computes `softplus`, then `tanh`, then multiplies by the input.

## Negative Logic (Prohibited Paths)

- Do NOT add an operation kind for any of these functions. A new kind would duplicate rules that the composition already has.
- Do NOT remove the bounding step from `elu`. Selection alone keeps an infinite value out of the value, but not out of the gradient, because the backward rule of the exponential multiplies by `exp(z)` on the unused branch.
- Do NOT replace `choose` with multiplication by the mask. The discarded branch can be infinite, and multiplication would turn it into NaN.

## Edge Cases

- `elu` on a large positive input computes `exp(0)` on the discarded side, because the bounding step replaces the positive input first. The exponential is therefore finite, and neither the value nor the gradient is NaN.
- `elu` for an input very close to zero loses relative precision in `exp(x) - 1`. The composed form does not correct this.
- On the negative side, the gradient of `leakyRelu` is the slope `s`, and that of `elu` is `alpha * exp(x)`. Both are nonzero when `s` or `alpha` is nonzero.

## Depth

DEPTH MODERATE. Four short compositions. Deletion test: each activation would otherwise restate its mask and its derivative, and the derivatives would not be checked against one rule table.

## Grill Log

- **Q:** Why compose these activations instead of adding operation kinds for them?
  **A:** Each one is an expression in kinds that already have rules. A new kind would need its own rule, which would repeat what the composition already gives. **RESOLVED**
- **Q:** Why does `elu` replace positive inputs with zero before the exponential, when `choose` already drops the unused branch?
  **A:** `choose` keeps a non-finite value out of the result, but the backward rule of the exponential multiplies the incoming gradient by `exp(x)` on that branch. The gradient there is zero, so a large positive input gives zero times infinity, which is NaN. Bounding the input first makes the exponential finite on the unused side, so the gradient stays finite. **RESOLVED**
- **Q:** Is `mish` differentiable to any order?
  **A:** Yes. `softplus`, `tanh`, and multiplication are each differentiable to any order, so their composition is too. **RESOLVED**

## Referenced by

[[Composite functions]] · [[test/Kit/AutogradPointwiseTest]]
