---
type: adr
status: accepted
date: 2026-12-16
tags: [adr]
aliases: [ADR-0004, Internal Validation]
---

# ADR-0004: Internal fluent validation

## Context

Units accept configuration, manifests, and fact records. Each needs the same guarantees: a stable failure code, a message, and a single conversion point into the package error type. Writing ad hoc checks in each unit produces inconsistent codes and silent defaults.

## Decision

Validators are built with `schema` from `check` rules in [[src/Kit/Core/Validation/Rules]]. Each unit exports `validateX` for inspection and enforces at its boundary, converting a failure into `KitError` through `enforce`. Shared predicates live in [[src/Kit/Core/Validation/Predicates]].

## Consequences

- Every rule carries a stable code in the `AI` range. A failure is matchable without parsing messages.
- A validator never supplies a default. A failing value is refused.
- The external validator package is the rule engine; the wrapper is the only place rule construction is written.
- Test fact records are checked by the same schema mechanism; see [[architecture/QUALITY]].

## Alternatives considered

- Hand-written checks per unit. Rejected: inconsistent codes and duplicated predicates.
- Exceptions for validation failure. Rejected: the package answers every fallible operation with a `Result`.

## Referenced by

- [[decisions/_MOC]]
- [[seams/Validation]]
- [[architecture/QUALITY]]
- [[architecture/LANGUAGE]]
