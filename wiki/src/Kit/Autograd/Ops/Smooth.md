---
type: module
path: "@root/src/Kit/Autograd/Ops/Smooth.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, ops, smooth]
aliases: [Smooth, Kit.Autograd.Ops.Smooth]
---

# Smooth

> `@Kit.Autograd.Ops.Smooth`: differentiable square root, sine, cosine, error function, and softplus.

## Purpose

Records the smooth pointwise functions that the arithmetic module does not cover. Each function is one recorded node. Its backward rule is written in recorded operations, so a second or higher derivative comes from running the engine again on the extended tape.

## Interface

### Signatures

```pudu
export fn sqrt(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn sin(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn cos(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn erf(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn softplus(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
```

### Governance

- Each function records one `Op` kind: `SquareRoot`, `Sine`, `Cosine`, `ErrorFunction`, or `Softplus`. Each kind has one `OpInfo` in [[Op]] and one rule in [[Backward]].
- `sqrt`, `sin`, and `cos` take their values from [[Elementwise]] (native where the table has one). `erf` takes its value from [[Special]]. `softplus` takes its value from [[Elementwise]] and [[Math]], and records one node with no intermediate on the tape.
- Rule functions for these kinds live in [[Pointwise]]. The ops tier therefore never depends on the rules tier.

### Rules

| Kind | Rule for output gradient `g` |
| ---- | ---- |
| `SquareRoot` | `g / (2 * out)` |
| `Sine` | `g * cos(x)` |
| `Cosine` | `-g * sin(x)` |
| `ErrorFunction` | `g * (2 / sqrt(pi)) * exp(-x^2)` |
| `Softplus` | `g * sigmoid(x)` |

Each factor is a call to a recorded operation from [[Smooth]], [[Arith]], or [[Structure]]. The gradient is therefore itself on the tape. For `SquareRoot`, `out` is the recorded output node, which is also differentiable.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[Elementwise]], [[Math]], [[Special]], [[Error]]
- **Consumed by:** [[Pointwise]], [[Activations]], [[Backward engine]] (through the rules table)

## Algorithm

1. Each function computes its value with the tensor kernels and records the node with `Tape.record`. It answers the next tape beside the result.
2. `softplus` uses the stable form `max(x, 0) + log1p(exp(-|x|))`, so large positive and large negative inputs do not overflow. Its operands are kernel results, and only the final node is recorded.
3. The rule factors are computed by [[Pointwise]] as taped operations, so they are not raw kernel calls.

## Negative Logic (Prohibited Paths)

- Do NOT compose `softplus` from `log` and `exp` at a call site. The composition overflows for large inputs.
- Do NOT mask the `SquareRoot` slope at zero. An infinite slope there is a modelling error that the caller must see.
- Do NOT write a rule with raw kernels or constant gradients.

## Edge Cases

- `sqrt(0)` has value 0 and an infinite slope. The gradient is returned as infinite and is not masked.
- `sqrt` of a negative input has a NaN value from the reference kernel, and its gradient is NaN.
- `softplus` of a large positive input is close to the input. Of a large negative input, it is close to `exp(x)`. Neither overflows.
- `erf` is odd and bounded in (-1, 1). Its slope is largest at zero.

## Depth

DEPTH MODERATE. Five functions, each one kernel and one rule. Deletion test: without this module, each caller would restate the smooth derivatives, and second derivatives through them would be lost.

## Grill Log

- **Q:** Should `sqrt` mask the slope at zero so that a zero input gives a finite gradient?
  **A:** No. The true slope at zero is infinite. Masking it would hide a modelling error, such as a norm of a zero vector used without an epsilon, from the caller who must fix it. The infinite gradient is returned and not masked. **RESOLVED**
- **Q:** Why is `softplus` a primitive instead of `log(1 + exp(x))` composed from the arithmetic operations?
  **A:** The composition overflows. `exp(x)` is infinite for large `x`, so the result is infinite although the true value is close to `x`. A primitive computes the stable form directly and records the exact derivative, `sigmoid(x)`. **RESOLVED**

## Variants

- Rejected: one generic unary node carrying a function tag. The closed enum keeps each rule explicit, as in [[Op]].

## Referenced by

[[Op]] · [[Pointwise]] · [[Activations]] · [[test/Kit/AutogradPointwiseTest]]
