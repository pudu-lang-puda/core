---
type: module
path: "@root/src/Kit/Autograd/Check/Gradcheck.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, check, gradcheck]
aliases: [Gradcheck, Kit.Autograd.Check.Gradcheck]
---

# Gradcheck

> `@Kit.Autograd.Check.Gradcheck`: analytic gradients compared against central finite differences.

## Purpose

Validates recorded functions by comparing the analytic gradient of the summed output at a set of input tensors against central differences. The subject is rebuilt on a fresh tape for every probe: once analytically, then twice per input element with that element nudged up and down by a step. Probes run in binary64.

## Interface

### Signatures

```pudu
export type Inputs = { tape: Tape, vars: Array[Var] }
export type Subject = Mapper[Inputs, Result[(Tape, Var), KitError]]
export type Verdict = { worst: Float64, probes: Int, passed: Bool }
export const STEP: Float64
export const TOLERANCE: Float64
export fn check(subject: Subject, points: &Array[Tensor], step: Float64, tolerance: Float64) -> Result[Verdict, KitError]
```

### Governance

- Inputs are cast to `Float64` before probing; the analytic path is recorded once with tracked leaves.
- Numeric probes run on a paused tape so no nodes accumulate, and evaluate the summed output as a scalar.
- The gap is `|analytic - numeric| / max(1, |numeric|)`; the verdict records the worst gap over every element and whether it is within tolerance. NaN gaps fail.
- `STEP` is `1e-6` and `TOLERANCE` is `1e-6` in binary64.

### Linkage

- **Requires:** [[Tape]], [[Structure]], [[Backward engine]], [[Tensor]], [[Callback]] (`Mapper`), [[DType]].
- **Consumed by:** the autograd tests and gradient regression tests in later units.

## Algorithm

1. Cast every point to `Float64` and record the subject on a fresh tape with tracked leaves.
2. Sum the output and run `Engine.grad` to obtain one analytic gradient tensor per input.
3. For each input and each element:
   - evaluate the subject on a paused tape at points with that element moved by `+step`;
   - evaluate again with `-step`;
   - take `(above - below) / (2 * step)` and compute the relative gap against the analytic value;
   - keep the worst gap, treating NaN as worst.
4. Answer a verdict with `worst`, `probes`, and `passed = !NaN && worst <= tolerance`.

## Negative Logic (Prohibited Paths)

- Do NOT reuse a tape across probes; a stale tape would leak recorded nodes into numeric values.
- Do NOT compare absolute error alone; scaling by `max(1, |numeric|)` keeps relative tolerance meaningful near large values.
- Do NOT treat NaN as passing; a NaN gap sets the worst value and fails the verdict.

## Edge Cases

- A subject that fails to record or evaluate returns its `KitError` rather than a verdict.
- An input with zero elements produces zero probes and passes trivially; callers should pass non-empty inputs.
- Non-smooth points such as a relu kink are probed away from the kink; central differences otherwise disagree legitimately.

## Depth

DEPTH MODERATE. The module hides tape lifecycle and probe math from every test. Deletion test: each test would rebuild central differences with its own step and tolerance handling.

## Grill Log

- **Q:** Why cast probes to binary64? **A:** Finite differences lose meaningful digits in narrower dtypes. _Rationale:_ binary64 gives a trustworthy oracle for the analytic gradient. _Rejected:_ probing in the input dtype. **RESOLVED**
- **Q:** Why sum the output before differentiating? **A:** It gives one scalar objective for every test subject. _Rationale:_ central differences of the summed output are well defined for any shape. _Rejected:_ requiring scalar-only subjects. **RESOLVED**

## Variants

- Rejected: complex-step differentiation; not supported by comparisons and absolute-value elements in the op set.

## Referenced by

[[Kit.AutogradTest]]
