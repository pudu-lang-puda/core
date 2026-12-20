---
type: seam
capacity: BACKBONE
lifecycle: BACKBONE
tags: [seam, backbone]
aliases: [Fluent Validation, Validator Seam]
---

# Validation (seam)

## Classification

BACKBONE. Every unit that accepts configuration, manifests, or facts checks them through this seam.

## Adapters

| Adapter | Source | Role |
| --- | --- | --- |
| External validator | `PuduLangValidator` package, declared in `pudu.toml` | Supplies `Rule`, `Validator`, and `Result`. |
| Internal wrapper | [[src/Kit/Core/Validation/Rules]] | Builds schemas and enforces them to `KitError`, and gives flat helpers. |
| Provider | [[src/Kit/Core/Validation/Provider]] | Declares `HasValidator`, owns the only `Validator.validate` calls through `validate`, `validateOk`, and `run`, and re-exports field companions. |
| Predicates | [[src/Kit/Core/Validation/Predicates]] | Shared predicates composed by unit validators. |

Units build rules through the internal wrapper and declare each record's schema with `impl HasValidator`. Where a signature must name the external result or validator type, the unit imports that type from the external package directly; the wrapper does not re-export it.

## Surface

- `schema` builds a validator from flat rules. `check` builds one rule from a field selector, a predicate, a stable code, and a message.
- `HasValidator` exposes a type's private validator through `validator(self: &Self)`. `validate(value)` runs that validator and returns the full result; `validateOk(value)` returns `Ok(value)` or the failing result unchanged.
- `run(validator, value)` executes an explicit validator for context-dependent schemas (manifest ranks) and built-in containers (`Array[Group]`) that cannot own a trait implementation. `Rules.holds` and `Rules.failures` delegate to it.
- `Rules.enforce(validator, subject)` returns the subject or an `KitError` of kind `InvalidArgument` naming every broken rule.
- Each unit keeps a thin `validateX` for inspection and a checked constructor or step for boundaries. Example: `validateOptions` and `checked` in [[src/Kit/Cpu/Config/Options]].
- `Validator.validate` is called only in Provider.

## Refusal policy

A failing validation never produces a default value. The boundary returns an error whose code is in the `AI` range, so a caller can match on it.

## Health

- The validator package is pinned to `^0.1.1` in `pudu.toml`.
- Interface violations: none known. A call to `Validator.validate` outside Provider, or a per-type runner that bypasses `HasValidator` and Provider `run`, is a finding for review.

## Referenced by

- [[seams/_MOC]]
- [[architecture/QUALITY]]
- [[decisions/ADR-0004-internal-fluent-validation]]
- [[decisions/ADR-0006-hasvalidator-provider]]
- [[subsystems/Foundation]]
- [[subsystems/Hardware backends]]
