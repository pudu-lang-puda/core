---
type: module
path: "@root/src/Kit/Cpu/Config/Options.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit/Cpu/Config/Options|Options]]"
depth_score: 0.61
depth_status: DEEP
coupling: 2.0
interface_stability: 0.93
tags: [module, deep, cpu, config, validation]
aliases: [Options, Kit.Cpu.Config.Options]
---

# Options

> /** @Kit.Cpu.Config.Options: the host backend's options and the validator guarding them */

## Purpose

Defines how a CPU backend runs. The only option is `workers`, which bounds parallel kernel fan-out. Options are validated with the internal fluent validation: every rule that a set of options breaks is reported with its code and message. Callers reach a backend only through options that pass.

## Interface

### Signatures

```pudu
type Options = { workers: Int }

const SINGLE: Options = Options{workers: Limits.MIN_WORKERS}

fn validateOptions(options: &Options) -> Validation.ValidationResult

fn checked(options: Options) -> Result[Options, KitError]
```

`optionsValidator` is private to the unit. It builds one rule on the field `workers`: the value must lie within `MIN_WORKERS` and `MAX_WORKERS` inclusive, with rule code `WORKERS_OUT_OF_RANGE` and a message stating the bounds. `impl HasValidator for Options` returns this builder.

### Governance

- Every options value that reaches a backend passes `checked`. `validateOptions` is the diagnostic form and never changes state; it delegates to Provider `validate`, which runs the `HasValidator` implementation.
- `SINGLE` is the always-valid default. It is built from `Limits.MIN_WORKERS`.
- The rule set is defined in one private function, so there is one validator for the trait path, diagnostics, and construction. `checked` calls `Rules.enforce` over `optionsValidator` at the boundary.

### Linkage

- **Requires:** [[src/Kit/Cpu/Constants/Limits|Limits]] (bounds and code), [[src/Kit/Core/Validation/Provider|Provider]] (`HasValidator`, `validate`), [[src/Kit/Core/Validation/Rules|Rules]] (schema, check, enforce), [[src/Kit/Core/Validation/Predicates|Predicates]] (within-range predicate), [[src/Kit/Core/Errors/Error|KitError]], the internal fluent validation result and validator.
- **Consumed by:** [[src/Kit/Cpu/Backend/Cpu|Cpu backend]], [[test/Kit/TensorTest|TensorTest]].

## Algorithm

1. `optionsValidator` builds a schema with one `check` on `workers`. The predicate is `isWithin(workers, MIN_WORKERS, MAX_WORKERS)`.
2. `impl HasValidator for Options` returns `optionsValidator()`.
3. `validateOptions` calls Provider `validate(options)` and returns every rule failure with its code and message.
4. `checked` builds `optionsValidator` and runs `Rules.enforce` over it. On success it returns the options unchanged. On failure it returns an invalid-argument error that names each broken rule.
5. `SINGLE` is a constant record with one worker.

## Negative Logic (Prohibited Paths)

- Do NOT accept an options value with `workers` outside the bounds in any entry point.
- Do NOT clamp `workers` silently. A bad count is an error.
- Do NOT add a second validator. Extend the one rule set.
- Do NOT call `Validator.validate` outside Provider; `validateOptions` uses `validate` and `checked` uses `Rules.enforce`.
- Do NOT use `validateOptions` as the gate for construction. Construction goes through `checked`.

## Edge Cases

- `workers` of zero, a negative count, and any count above `MAX_WORKERS` all break the rule with `AI0301`.
- The bounds themselves (1 and 256) are accepted.
- `checked` reports the broken rule through an invalid-argument error. The `AI0301` code appears in the validation result; the enforced error carries the invalid-argument code, as the tensor tests observe.

## Depth

DEPTH 0.61 (DEEP). One field and one predicate, but the module hides the validator construction, the bounds wiring and the two entry points behind two functions.
Deletion test: removing it forces every backend constructor to re-implement the bounds check and its message.

## Grill Log

- **Q:** Should out-of-range workers be clamped? **[RESOLVED]**
  **A:** No. They are refused with a named rule. _Rationale:_ a silent clamp hides a misconfiguration from the caller. _Rejected:_ clamping to the nearest bound.
- **Q:** Should there be one validator for diagnostics and construction? **[RESOLVED]**
  **A:** Yes. Both entry points read one private rule set. _Rejected:_ separate rule sets (they drift).
- **Q:** What does the always-valid default use? **[RESOLVED]**
  **A:** The minimum worker count, which every host can honour. _Rejected:_ the host processor count (would vary by machine).
- **Q:** Should `validateOptions` take the options by reference? **[RESOLVED]**
  **A:** Yes. It is a read-only diagnostic. _Rejected:_ by value (copies a record needlessly for a pure check).

## Variants

Rejected shapes:

- Exceptions for invalid options: the package returns results, not panics.
- A builder with setters: the record has one field, so a literal is clearer.

## Referenced by

[[src/Kit/Cpu/_MOC|Cpu]] · [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] · [[src/Kit/Core/Validation/Provider|Provider]] · [[test/Kit/TensorTest|TensorTest]]
