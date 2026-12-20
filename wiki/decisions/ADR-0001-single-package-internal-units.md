---
type: adr
status: accepted
date: 2026-12-16
tags: [adr]
aliases: [ADR-0001, Single Package]
---

# ADR-0001: One package, internal units

## Context

The AI framework spans many concerns: numerics, backends, differentiation, models, training, inference, and interoperability. Splitting each into its own published package would multiply versioning, and the concerns depend on one another heavily.

## Decision

The package is a single published package, `@pudu-lang-puda/core`, with one module root, `Kit`. Its internal structure is a set of units declared in `units.toml`. Each unit has a module prefix, a layer, a dependency list, and an external list. The dependency gate enforces that the declared structure matches the source.

## Consequences

- Units are not published separately; a unit boundary is a review and gate boundary only.
- Adding a unit requires a manifest entry first. A module outside every declared prefix is finding DAG009.
- Planned units are reserved in the manifest and must not gain source until active, DAG007.
- The layer order in [[architecture/LAYERS]] is the only legal direction of dependency.

## Alternatives considered

- Separate packages per concern. Rejected: versioning cost and cross-package churn during early foundation work.
- No declared structure, relying on review. Rejected: dependency direction drifts without a check.

## Referenced by

- [[decisions/_MOC]]
- [[architecture/LAYERS]]
- [[subsystems/Dependency gate]]
- [[handoffs/2026-12-16-foundation|Foundation handoff]]
