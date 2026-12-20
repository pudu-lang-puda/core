---
type: adr
status: accepted
date: 2026-12-19
tags: [adr]
aliases: [ADR-0006, HasValidator Provider]
---

# ADR-0006: Trait-keyed validation provider

## Context

Every validated unit needs to run its schema over its record and convert refusals at its boundary. Repeating `let validator = optionsValidator(); Validator.validate(&validator, *options)` in each domain leaves the external runner call spread across the package, while adding a new validated record repeats the same pattern and type-level forms would otherwise hand-copy per-field error shapes.

Pudu 0.1.5 provides generics with trait bounds, orphan-checked implementations, `Std.Types.Record` templates, and `derive`. Derives synthesize implementations from field shapes for generic traits, while validation predicates and codes are specific to each domain type.

## Decision

[[src/Kit/Core/Validation/Provider]] declares `HasValidator` with one method returning `Validator.Validator[Self]`, the generic runner `validate[T: HasValidator]`, its Result form `validateOk`, the explicit-validator runner `run`, and the type-level companions `FieldErrors[T]` and `FieldResults[T, E]` built from `Std.Types.Record` templates.

Each validated record implements `HasValidator` beside its declaration, returning its private schema builder. The module keeps any thin exported `validateX` wrapper for inspection and its boundary check. `Rules.holds` and `Rules.failures` delegate to `run`; `Validator.validate` is called only in Provider.

## Consequences

- A new validated record adds one impl and one private schema builder; callers use `validate(&value)` or the module wrapper.
- Domain modules no longer call the external validator runner directly; the provider is the single runtime path.
- `Array[Group]` cannot implement the trait under Pudu's orphan rule (neither the trait nor the nominal type is declared there), so the group-list schema remains explicit and is executed through `run` by its module wrapper.
- Rules stay runtime values built with `Rules.schema` and `Rules.check`; templates only shape per-field error and result records.

## Alternatives considered

- Repeated `validateX` functions calling the external validator. Rejected: duplicates the runner call and drifts.
- A global registry keyed by type name. Rejected: loses compile-time checking and needs runtime type names.
- Deriving `HasValidator` from record shape. Rejected: derives work from field shapes, while validation needs per-field predicates and stable codes that cannot be inferred.

## Referenced by

- [[decisions/_MOC]]
- [[seams/Validation]]
- [[architecture/QUALITY]]
- [[src/Kit/Core/Validation/Provider]]
- [[src/Kit/Core/Validation/Rules]]
