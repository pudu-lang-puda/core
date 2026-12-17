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
| Internal wrapper | [[src/Ai/Core/Validation/Rules]] | Builds schemas, enforces them to `AiError`, and gives flat helpers. |
| Predicates | [[src/Ai/Core/Validation/Predicates]] | Shared predicates composed by unit validators. |

Units build their rules through the internal wrapper. Where a signature must name the external result or validator type, the unit imports that type from the external package directly; the wrapper does not re-export it.

## Surface

- `schema` builds a validator from rules. `check` builds one rule from a field selector, a predicate, a stable code, and a message.
- `holds` answers a boolean. `failures` lists messages. `enforce` returns the subject or an `AiError` of the invalid-argument kind.
- Each unit exports `validateX` for inspection and a checked constructor for boundaries. Example: `validateOptions` and `checked` in [[src/Ai/Cpu/Config/Options]].

## Refusal policy

A failing validation never produces a default value. The boundary returns an error whose code is in the `AI` range, so a caller can match on it.

## Health

- The validator package is pinned to `^0.1.1` in `pudu.toml`.
- Interface violations: none known. A unit that bypasses the wrapper is a finding for review.

## Referenced by

- [[seams/_MOC]]
- [[architecture/QUALITY]]
- [[decisions/ADR-0004-internal-fluent-validation]]
- [[subsystems/Foundation]]
- [[subsystems/Hardware backends]]
