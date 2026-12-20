---
type: module
path: "@root/src/Kit/Nn/Modules/Compose.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, modules, compose]
aliases: [Compose, Kit.Nn.Modules.Compose]
---

# Compose

> `@Kit.Nn.Modules.Compose`: sequential and residual composition of modules, with prefixed parameter stores.

## Purpose

Builds composite modules from existing ones. Each child keeps its own parameter names under its own name, so a composed module's local store holds `child.name + "." + localName` entries and the root prefix added by `Kit` yields one flat state dictionary. Sequential runs children in order; residual adds a child's output to its input.

## Interface

### Signatures

```pudu
export fn sequential(name: Str, children: &Array[Module]) -> Result[Module, KitError]
export fn residual(name: Str, child: Module) -> Result[Module, KitError]
export fn prefixed(prefix: Str, store: &Store) -> Result[Store, KitError]
```

### Governance

- `sequential` requires at least one child and rejects duplicate child names (`InvalidArgument`).
- Child parameters are copied into the composite store under `child.name + "." + localName`, preserving frozen flags; no two children may collide.
- `residual` has exact shape agreement between input and child output (`ShapeMismatch` otherwise); the output is the recorded sum of child output and input.
- Every child runs through `Kit.run` so its name is scoped consistently at any depth.
- Composition preserves children as values; no mutable registry exists.

### Linkage

- **Requires:** [[Kit]], [[Store]], [[Arith]], [[Shape]], [[Var]], [[Error]].
- **Consumed by:** [[Attention]] (transformer block), tests, and callers assembling custom models.

## Algorithm

1. `prefixed(prefix, store)` inserts each entry of `store` under `prefix + name` into a fresh store; a collision fails with `InvalidArgument`.
2. `sequential` checks non-empty and unique names, merges each child's store through `prefixed(child.name + ".", child.params)`, and builds a module whose step threads `pass` through `Kit.run(child, ...)` for each child in order, returning the final pass and variable.
3. `residual` prefixes the child's store by `child.name + "."`, runs the child once through `Kit.run`, checks the output shape equals the input shape, records `Arith.add(tape, &out, input)`, and answers the updated pass and sum.

## Negative Logic (Prohibited Paths)

- Do NOT drop the child prefix when merging stores; parameter lookup depends on `Kit.run`'s scoping.
- Do NOT allow residual addition to broadcast silently; shapes must match exactly.
- Do NOT mutate children or their stores in place.
- Do NOT short-circuit sequential on an error; propagate it with `?`.

## Edge Cases

- `sequential` with one child is the identity composition and keeps that child's name under the composite name.
- An empty child list fails with `InvalidArgument`.
- A child with no parameters contributes nothing to the store.
- Residual over a module with no parameters is still valid; only the input and output shapes are checked.

## Depth

DEPTH MODERATE. Prefix merging and step threading live here. Deletion test: every composite architecture would repeat store prefixing and residual addition.

## Grill Log

- **Q:** Why prefix child parameters with the child's name at composition time? **A:** One flat store then maps one-to-one to scoped lookups. _Rationale:_ saving, loading, and freezing operate on one state dictionary with readable paths. _Rejected:_ resolving names dynamically from a tree at lookup time. **RESOLVED**
- **Q:** Why require equal shapes in residual rather than broadcasting? **A:** Residual connections are defined as identity additions. _Rationale:_ silent broadcasting would hide a projection mismatch. _Rejected:_ implicit broadcasting. **RESOLVED**

## Variants

- Rejected: a generic functional map over child steps without names; names are required for state dictionaries.

## Referenced by

[[Attention]] · [[Kit.NnTest]]
