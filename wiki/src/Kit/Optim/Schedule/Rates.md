---
type: module
path: "@root/src/Kit/Optim/Schedule/Rates.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, optim, schedule, rates]
aliases: [Rates, Kit.Optim.Schedule.Rates]
---

# Rates

> `@Kit.Optim.Schedule.Rates`: learning-rate plans and the kind-keyed const table that evaluates them.

## Purpose

Describes a learning-rate plan as data and evaluates it at a step index. Each closed `Kind` maps to one prebuilt curve function in a const table. `Plan` implements `HasValidator` over a private flat schema; `validatePlan` delegates to Provider `validate`, and `checked` enforces the schema at the boundary of `rate`.

## Interface

### Signatures

```pudu
export type Kind = | Constant | Step | Exponential | Cosine | WarmupCosine
export type Plan = { kind: Kind, base: Float64, minimum: Float64, stepSize: Int, decay: Float64, warmup: Int, total: Int }
export type Point = { plan: Plan, step: Int }
export type Curve = Mapper[Point, Float64]

export const ALL: Array[Kind]
export fn constant(base: Float64) -> Plan
export fn step(base: Float64, stepSize: Int, decay: Float64, minimum: Float64) -> Plan
export fn exponential(base: Float64, decay: Float64, minimum: Float64) -> Plan
export fn cosine(base: Float64, total: Int, minimum: Float64) -> Plan
export fn warmupCosine(base: Float64, warmup: Int, total: Int, minimum: Float64) -> Plan
export fn validatePlan(plan: &Plan) -> Validation.ValidationResult
export fn checked(plan: Plan) -> Result[Plan, KitError]
export fn rate(plan: &Plan, step: Int) -> Result[Float64, KitError]
```

### Governance

- Every numeric field must be finite; `base > 0`, `minimum >= 0`, `decay > 0`, `stepSize > 0` for step plans, `total > 0` for cosine and warmup plans, `warmup >= 0` and `warmup <= total` for warmup plans; step index is clamped below at zero.
- `planValidator` is private. `impl HasValidator for Plan` returns it, `validatePlan` calls Provider `validate(plan)`, and `checked` calls `Rules.enforce(&validator, plan)` so invalid plans return an invalid-argument error.
- `rate` validates through `checked` and looks the curve up in `CURVES` keyed by `Kind`; a missing entry fails with `UnsupportedOperation` (unreachable while the table is complete).
- Curves:
  - Constant: `base`.
  - Step: `max(minimum, base * decay ^ floor(step / stepSize))`.
  - Exponential: `max(minimum, base * decay ^ step)`.
  - Cosine: `minimum + 0.5 * (base - minimum) * (1 + cos(pi * min(step, total) / total))`.
  - WarmupCosine: for `step < warmup`, `base * (step + 1) / warmup`; afterwards cosine from `base` to `minimum` over the remaining `total - warmup` steps, clamped at `minimum` for `step >= total` and when `warmup == total`.
- Powers use `Std.Math.Float.powf`; a failed power evaluates as zero (unreachable for valid plans).

### Linkage

- **Requires:** [[Rules]] (`schema`, `check`, `enforce`), [[src/Kit/Core/Validation/Provider|Provider]] (`HasValidator`, `validate`), [[Callback]] (`Mapper`), [[Error]], [[KitError]], `Std.Math.Float`, validation result and validator.
- **Consumed by:** training loops, [[Optimizers]], tests.

## Algorithm

1. Factories fill a `Plan` record with the kind and its relevant fields; irrelevant fields keep neutral values (`stepSize` 1, `decay` 1.0, `warmup` 0, `total` 1).
2. `planValidator` builds a flat schema of checks on base, minimum, decay, stepSize, warmup, total, and the kind-dependent step/total relations through helper predicates.
3. `impl HasValidator for Plan` returns `planValidator()`; `validatePlan` calls Provider `validate(plan)`; `checked` calls `Rules.enforce` over `planValidator` and returns the plan or `InvalidArgument`.
4. `rate` validates through `checked`, clamps a negative step to zero, reads `CURVES.get(kind)`, and evaluates the curve at `Point{plan, step}`.

## Negative Logic (Prohibited Paths)

- Do NOT branch on `kind` inside `rate`; read the curve table.
- Do NOT return a negative rate; `minimum` is non-negative and interpolation stays between `minimum` and `base`.
- Do NOT divide by zero when `total`, `warmup`, or `stepSize` is zero; validation refuses those plans.
- Do NOT silently clamp a bad plan; validation fails.
- Do NOT call `Validator.validate` directly; Provider owns the runner and `checked` delegates refusal formatting to `Rules.enforce`.

## Edge Cases

- A step beyond `total` holds the cosine curve at `minimum`.
- Warmup of zero behaves as cosine from step zero; warmup equal to total warms up and then holds `minimum`.
- A negative step is evaluated as step zero.
- `Step` with `stepSize` one decays every step; `decay` one makes step and exponential constant.

## Depth

DEPTH MODERATE. Validation and all five curve formulas live behind one table. Deletion test: training loops would re-derive schedules with inconsistent clamps.

## Grill Log

- **Q:** Why a table of curve functions keyed by kind? **A:** The kind-dispatch law and one place to see every schedule. _Rationale:_ adding a schedule adds one enum variant, one curve, and one table entry. _Rejected:_ a match chain inside `rate`. **RESOLVED**
- **Q:** Why validate inside `rate` rather than only in factories? **A:** Plans are plain data records that callers can build directly. _Rationale:_ the boundary must refuse malformed plans regardless of how they were built. _Rejected:_ trusting factory construction. **RESOLVED**

## Variants

- Rejected: stateful schedule objects with `step()` methods; plans and steps are values.

## Referenced by

[[Optimizers]] · [[src/Kit/Core/Validation/Provider|Provider]] · [[Kit.OptimTest]]
