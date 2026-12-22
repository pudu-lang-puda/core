---
type: module
path: "@root/src/Kit/Optim/Groups/Parameters.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, optim, groups, parameters]
aliases: [Parameters, Kit.Optim.Groups.Parameters]
---

# Parameters

> `@Kit.Optim.Groups.Parameters`: hyperparameters, parameter groups, and assignment of parameter names to group overrides.

## Purpose

Defines the hyperparameter record shared by every optimizer, validates it, and assigns each parameter name the hyperparameters of the first matching group. A group selects parameters by name prefixes and may override any hyperparameter; unmatched names use the base hyperparameters.

## Interface

### Signatures

```pudu
export type Hyper = { learningRate: Float64, weightDecay: Float64, momentum: Float64, beta1: Float64, beta2: Float64, epsilon: Float64 }
export type Group = { name: Str, prefixes: Array[Str], hyper: Hyper }
export type Assignment = { name: Str, hyper: Hyper }

export const DEFAULT: Hyper
export fn validateHyper(hyper: &Hyper) -> Validation.ValidationResult
export fn validateGroups(groups: &Array[Group]) -> Validation.ValidationResult
export fn assign(names: &Array[Str], base: Hyper, groups: &Array[Group]) -> Fallible[Array[Assignment]]
```

### Governance

- Hyperparameters carry rule codes `OPT0301`–`OPT0306`: learning rate finite and non-negative (`OPT0301`); weight decay finite and non-negative; momentum finite in `[0, 1)`; beta1 finite in `[0, 1)`; beta2 finite in `[0, 1)`; epsilon finite and positive.
- `hyperValidator` is private and returned by `impl HasValidator for Hyper`. `validateHyper` delegates to Provider `validate(hyper)`.
- Group validation has two checks: unique non-empty names per group (`OPT0310`) and valid hyperparameters for every group (`OPT0311`). Prefix arrays are not separately validated.
- `Array[Group]` cannot implement `HasValidator` under Pudu's orphan rule, so `groupsValidator` is an explicit validator and `validateGroups` runs it through Provider `run`.
- Prefix matching: an empty prefix matches every parameter; otherwise a name matches when it equals the prefix or starts with `prefix + "."`. A group with an empty prefix list matches nothing. Groups are checked in order and the first match wins.
- `assign` enforces base hyperparameters and groups with `Rules.enforce` to `KitError` (`InvalidArgument`); it never supplies defaults.
- `DEFAULT` is `learningRate 0.001`, `weightDecay 0`, `momentum 0.9`, `beta1 0.9`, `beta2 0.999`, `epsilon 1e-8`.

### Linkage

- **Requires:** [[Rules]] (`schema`, `check`, `enforce`), [[src/Kit/Core/Validation/Provider|Provider]] (`HasValidator`, `validate`, `run`), [[Error]], `Std.Math.Float`, validation result and validator.
- **Consumed by:** [[Optimizers]] and tests.

## Algorithm

1. `hyperValidator` builds one flat schema with six field checks; `impl HasValidator for Hyper` returns it, and `validateHyper` calls Provider `validate(hyper)`.
2. `groupsValidator` builds a flat schema with two checks: unique non-empty names (`uniqueNames`) and valid hyperparameters for every group (`allHyperValid`, which checks each group through `validate(&group.hyper)`). `validateGroups` calls Provider `run(&groupsValidator(), *groups)`.
3. `assign` enforces both validators with `Rules.enforce(&hyperValidator(), base)?` and `Rules.enforce(&groupsValidator(), *groups)?`. It loops over `names` and for each scans `groups` in order, comparing prefixes; the first match supplies that group's hyperparameters, otherwise the base is used.

## Negative Logic (Prohibited Paths)

- Do NOT let a later group override an earlier group's match; first match wins.
- Do NOT default invalid hyperparameters or clamp them.
- Do NOT accept blank group names or duplicates.
- Do NOT treat an empty prefix list as matching every name; only an empty text prefix does.
- Do NOT call `Validator.validate` directly; `validateHyper` uses Provider `validate`, `validateGroups` uses Provider `run`, and `assign` uses `Rules.enforce`.
- Do NOT select parameters by tensor shape or dtype; names are the stable identity.

## Edge Cases

- A group with an empty prefix list matches nothing; a group with `[""]` matches everything.
- A prefix `"encoder"` matches `"encoder"`, `"encoder.attn.weight"`, but not `"encoders.weight"`.
- An empty group list assigns the base hyperparameters to every name.
- An empty name list produces an empty assignment array.

## Depth

DEPTH MODERATE. Validation, prefix matching, and first-match assignment live here. Deletion test: optimizers would each re-derive matching and hyperparameter validation.

## Grill Log

- **Q:** Why match prefixes in order instead of by longest prefix? **A:** Ordered first-match is predictable and lets callers place a broad fallback last. _Rationale:_ one rule with no ambiguity. _Rejected:_ longest-prefix selection, which hides ordering intent. **RESOLVED**
- **Q:** Why store hyperparameters in every assignment rather than a group index? **A:** The optimizer step reads one record per parameter with no lookup chain. _Rationale:_ assignment happens once per step before walking parameters. _Rejected:_ group indices into the group array. **RESOLVED**
- **Q:** Why allow a learning rate of zero? **A:** A schedule may end at zero, and a step at rate zero is well defined: it moves nothing. _Rationale:_ the final step of a schedule stays valid. _Rejected:_ requiring a positive rate, which would reject that step. **RESOLVED**

## Variants

- Rejected: regex or glob selectors; dot-aware prefixes are readable and cheap.

## Referenced by

[[Optimizers]] · [[src/Kit/Core/Validation/Provider|Provider]] · [[Kit.OptimTest]] · [[test/Kit/ModuleHooksTest]]
