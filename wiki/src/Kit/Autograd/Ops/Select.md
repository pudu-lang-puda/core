---
type: module
path: "@root/src/Kit/Autograd/Ops/Select.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, ops, select]
aliases: [Select, Kit.Autograd.Ops.Select]
---

# Select

> `@Kit.Autograd.Ops.Select`: differentiable selection, absolute value, maximum, minimum, and clamping.

## Purpose

Records the operations that choose between values by a condition, and the operations whose derivative is piecewise. The condition is always a constant mask, so a comparison is never a node with a gradient.

## Interface

### Signatures

```pudu
export fn choose(tape: &Tape, mask: &Var, whenTrue: &Var, whenFalse: &Var) -> Result[(Tape, Var), KitError]
export fn abs(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn maximum(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn minimum(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn clamp(tape: &Tape, input: &Var, low: Float64, high: Float64) -> Result[(Tape, Var), KitError]
export fn holds(tape: &Tape, op: Elementwise.Compare, input: &Var, bound: Float64) -> Result[(Tape, Var), KitError]
```

### Governance

- `choose`, `abs`, `maximum`, and `minimum` each record one kind: `Choose`, `Absolute`, `Maximum`, or `Minimum`. `clamp` records no kind of its own. It is built from two `choose` calls and two `holds` masks.
- `choose` refuses a mask that is not `Bool` with `InvalidArgument`. The mask is an input of the node, and its rule answers a zero constant for it, so it never receives a gradient.
- `holds(op, x, bound)` answers the comparison of `x` with a scalar `bound` as a constant `Bool` variable, recorded with `Tapes.constant`. [[Activations]] uses it for `leakyRelu` and `elu`, and `clamp` uses it for both bounds.
- Operands broadcast under the same rules as [[Arith]]. A shape disagreement is refused by [[Elementwise]].
- Rule functions for these kinds live in [[Pointwise]].

### Rules

| Kind | Gradient rule for output gradient `g` |
| ---- | ---- |
| `Choose` | `whenTrue` receives `choose(mask, g, 0)`; `whenFalse` receives `choose(mask, 0, g)`; `mask` receives a zero constant |
| `Absolute` | `g * sign(x)`, where `sign(0)` is 0 |
| `Maximum` | `left` receives `g` where `left > right`; `right` receives `g` where `right > left`; at a tie each receives `g / 2` |
| `Minimum` | As `Maximum`, with the comparison reversed |
| `clamp` | `g` where `low <= x <= high`, including both bounds; zero outside |

Every weight and mask is a constant. Each rule is therefore a recorded combination of taped operations, and higher derivatives follow.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[Elementwise]], [[Create]], [[DType]], [[Error]]
- **Consumed by:** [[Pointwise]], [[Activations]], [[Backward engine]] (through the rules table)

## Algorithm

1. `choose` checks that the mask is `Bool`, computes the broadcast value with the reference select kernel, and records the mask, `whenTrue`, and `whenFalse` as inputs.
2. `abs` computes the value and records the node. Its rule reads the sign as a constant mask.
3. `maximum` and `minimum` compute the value and record both operands. Their rules compute the tie-aware weights as constants.
4. `clamp` refuses `low > high` and a NaN bound. It then computes `choose(x < low, low, choose(x > high, high, x))`. The bounds are scalar constants made with `Tapes.constant`, and the comparisons are `holds` masks.

## Negative Logic (Prohibited Paths)

- Do NOT implement `choose`'s backward by multiplying the gradient with the mask. A non-finite gradient on the discarded side would multiply to NaN and reach the other side.
- Do NOT give the mask a gradient. A comparison is piecewise constant.
- Do NOT build `clamp` from `maximum` and `minimum`. A tie at a bound would split the gradient, which is wrong for a bound.
- Do NOT accept a non-`Bool` mask in `choose`. A float mask would select by value rather than by condition.

## Edge Cases

- `abs` has slope 0 at 0, so a zero input gives a zero gradient from that element.
- At a `maximum` or `minimum` tie, each operand receives half the gradient. The result is the same when the operands swap places.
- `clamp` passes the gradient where `low <= x <= high`, including at both bounds, and blocks it outside.
- A NaN operand makes the value NaN, so the error stays visible in the result.
- `clamp` with `low > high`, or with a NaN bound, is refused with `InvalidArgument`.
- `choose` with a mask that is not `Bool` is refused with `InvalidArgument`.

## Depth

DEPTH MODERATE. Four kinds, one composed function, and one mask helper. Deletion test: the piecewise rules would be restated in each activation, and the choice between branches would be duplicated.

## Grill Log

- **Q:** What is the gradient of `abs` at zero?
  **A:** Zero. The function has a corner there, and the sign of zero is zero, so the gradient is blocked at that element. Choosing zero keeps the derivative finite at the one point where none is defined. **RESOLVED**
- **Q:** Why split a tie evenly in `maximum` and `minimum` instead of favouring one operand?
  **A:** An even split makes the result independent of operand order. Favouring the left operand would make `maximum(a, b)` and `maximum(b, a)` give different gradients for the same values. **RESOLVED**
- **Q:** Why does `clamp` pass the gradient at its bounds when a tie in `maximum` gives only half?
  **A:** A bound is part of the range, so the input at the bound is still a valid value and its gradient should flow. Built from `maximum` and `minimum`, a value exactly at a bound would receive half. `clamp` therefore uses two `choose` calls, which pass the gradient at the bounds and block it outside. **RESOLVED**
- **Q:** Why does `choose` send each side its gradient by selection and not by multiplying with the mask?
  **A:** Multiplying by a zero mask turns an infinite gradient into NaN, and that NaN would reach the other side. Selection gives the discarded side an exact zero and leaves the chosen side untouched. **RESOLVED**
- **Q:** Why must a mask never receive a gradient, and why must it be `Bool`?
  **A:** A mask is a comparison result. It is piecewise constant, so its derivative is zero almost everywhere, and the rule answers a zero constant for it. A float mask would select by value rather than by condition, so `choose` refuses it with `InvalidArgument`. **RESOLVED**

## Variants

- Rejected: `clamp` as a new `Op` kind. Two `choose` calls express it with the kinds already needed, so no extra rule is required.

## Referenced by

[[Op]] · [[Pointwise]] · [[Activations]] · [[test/Kit/AutogradPointwiseTest]]
