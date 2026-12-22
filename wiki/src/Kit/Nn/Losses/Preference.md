---
type: module
path: "@root/src/Kit/Nn/Losses/Preference.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, losses, preference, autograd]
aliases: [Preference, Kit.Nn.Losses.Preference]
---

# Preference

> `@Kit.Nn.Losses.Preference`: preference losses over log-probabilities, recorded on the tape.

## Purpose

Scores a chosen answer against a rejected answer, from their log-probabilities. Two losses also take a reference policy. Each loss is one recorded mean, a rank-zero tape variable, so its gradient follows by reverse-mode differentiation. The likelihood term is not part of these losses. The caller adds it.

## Interface

### Signatures

```pudu
export type Pairs = { chosen: Var, rejected: Var }
export fn direct(tape: &Tape, policy: &Pairs, reference: &Pairs, beta: Float64) -> Taped[Var]
export fn identity(tape: &Tape, policy: &Pairs, reference: &Pairs, beta: Float64) -> Taped[Var]
export fn oddsRatio(tape: &Tape, policy: &Pairs, beta: Float64) -> Taped[Var]
export fn contrastive(tape: &Tape, policy: &Pairs, margin: Float64) -> Taped[Var]
export fn prospect(tape: &Tape, policy: &Var, reference: &Var, desirable: &Array[Bool], options: &Prospect) -> Taped[Var]
export type Prospect = { beta: Float64, divergence: Float64, gain: Float64, loss: Float64 }
```

### Governance

- Every input is a non-empty rank-one variable with one element per example. Paired inputs share one shape. Unequal shapes, empty inputs, and a `desirable` list of another length are refused with `ShapeMismatch`.
- Settings are checked before any node is recorded. `beta` must be finite and positive. `margin` and `divergence` must be finite and not negative. `gain` and `loss` must be finite and not negative. A setting that fails is refused with `InvalidArgument`.
- `oddsRatio` takes mean log-probabilities per token. Each must be below zero. A value at or above zero is refused with `InvalidArgument`.
- The caller records reference values as constants, so that no gradient reaches them.
- The likelihood term is added by the caller. It needs logits, and its weight is a training choice.

### Linkage

- **Requires:** [[src/Kit/Autograd/Ops/Smooth]] (softplus), [[src/Kit/Autograd/Graph/Tape]]. Arithmetic, structure, and selection come from [[src/Kit/Autograd/Ops/Arith]] and [[src/Kit/Autograd/Ops/Structure]].
- **Consumed by:** [[test/Kit/PreferenceAdapterTest]].

## Algorithm

1. Shapes and settings are checked before any operation is recorded.
2. The margin is `m = (policy.chosen - policy.rejected) - (reference.chosen - reference.rejected)`.
3. `direct` takes `softplus(-beta * m)` through [[src/Kit/Autograd/Ops/Smooth]], then the mean. This equals `-log sigmoid(beta m)`.
4. `identity` takes the mean of `(m - 1 / (2 beta))^2`.
5. `oddsRatio` builds `d = chosen - rejected - (log(1 - e^chosen) - log(1 - e^rejected))`. Each `log(1 - e^x)` is one node. Its value is `log(-expm1(x))`, and its slope is `1 - e^(-value)`. The loss is the mean of `beta * softplus(-d)`, which equals `-beta log sigmoid(d)`.
6. `contrastive` takes `Arith.relu` of `margin - (chosen - rejected)`, then the mean. There is no mask.
7. `prospect` sets `r = policy - reference`. A desirable example costs `gain * (1 - sigmoid(beta (r - divergence)))`. An undesirable one costs `loss * (1 - sigmoid(beta (divergence - r)))`. The flag of each example chooses the sign of beta and the weight, as two constants. There is no branch per example on the tape. The costs are averaged.

## Negative Logic (Prohibited Paths)

- Do NOT compose `log(1 - e^x)` from `log`, `exp`, and subtraction. Near zero, `e^x` rounds to one and `1 - e^x` keeps no digits.
- Do NOT add the likelihood term inside these losses. Its weight and its logits belong to the caller.
- Do NOT put the divergence estimate on the tape. It is a plain number, so no gradient flows into it.
- Do NOT let a reference variable carry a gradient. The caller records the reference as constants.

## Edge Cases

- A log-probability of exactly zero in `oddsRatio` is refused. The term `log(1 - e^0)` is minus infinity.
- A log-probability very close to zero keeps its digits, because the node uses `expm1`.
- `identity` shifts its target by `1 / (2 beta)`. A small `beta` moves the target far from zero, which is valid.
- `contrastive` with a margin of zero gives a positive loss for every pair where the rejected answer scores higher.

## Depth

DEPTH DEEP. Five losses share one shape and setting check, one margin, and one recorded `log(1 - e^x)` node. Deletion test: each caller would repeat the checks, the reference margin, and the stable forms.

## Grill Log

- **Q:** Why is the likelihood term left to the caller?
  **A:** It needs logits, and its weight is a training choice. The preference losses see only log-probabilities. _Rationale:_ one loss then works for any model that gives log-probabilities. _Rejected:_ taking logits, which ties every loss to one model's output. **RESOLVED**
- **Q:** Why does `oddsRatio` record its own node for `log(1 - e^x)`?
  **A:** Composing it from `log`, `exp`, and subtraction loses all digits near zero, where `e^x` rounds to one. A single node computes `log(-expm1(x))` directly, and its slope `1 - e^(-value)` is exact. _Rejected:_ the composition, which answers zero for small log-probabilities. **RESOLVED**
- **Q:** Why is the reference divergence a plain number?
  **A:** The divergence is an estimate of the divergence between policy and reference. The method treats it as a constant. A tape node would let a gradient flow that the method does not define. _Rejected:_ a tape variable for the divergence. **RESOLVED**

## Referenced by

[[test/Kit/PreferenceAdapterTest]]
