---
type: module
path: "@root/src/Kit/Nn/State/Store.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, state, store]
aliases: [Store, Kit.Nn.State.Store]
---

# Store

> `@Kit.Nn.State.Store`: named parameter tensors: the state dictionary a model trains, saves, and loads.

## Purpose

Holds named tensors in insertion order with a frozen-name set. Parameters live outside any tape; a training step binds the store onto a fresh tape as tracked leaves, runs the forward pass against the bound variables, reads gradients back by name, and installs updated tensors into the store. Buffers such as running statistics live in the same store marked frozen so optimizers skip them.

## Interface

### Signatures

```pudu
export type Store = { order: Array[Str], tensors: Map[Str, Tensor], frozen: Set[Str] }
export type Stored[T] = Threaded[Store, T]
export type Bound = { vars: Map[Str, Var] }

export fn empty() -> Store
export fn insert(store: &Store, name: Str, tensor: Tensor) -> Fallible[Store]
export fn upsert(store: &Store, name: Str, tensor: Tensor) -> Fallible[Store]
export fn replace(store: &Store, name: Str, tensor: Tensor) -> Fallible[Store]
export fn get(store: &Store, name: Str) -> Fallible[Tensor]
export fn has(store: &Store, name: Str) -> Bool
export fn names(store: &Store) -> Array[Str]
export fn count(store: &Store) -> Int
export fn freeze(store: &Store, name: Str) -> Fallible[Store]
export fn unfreeze(store: &Store, name: Str) -> Fallible[Store]
export fn isFrozen(store: &Store, name: Str) -> Bool
export fn trainable(store: &Store) -> Store
export fn load(store: &Store, incoming: &Store) -> Fallible[Store]
export fn merge(store: &Store, other: &Store) -> Fallible[Store]
export fn bind(tape: &Tape, store: &Store) -> (Tape, Bound)
export fn varOf(bound: &Bound, name: Str) -> Fallible[Var]
export fn gradientsOf(grads: &Gradients, bound: &Bound, store: &Store) -> Fallible[Store]
```

### Governance

- `Store` and `Bound` are values; every update answers a new store. Order is insertion order and never reorders.
- `insert` rejects a duplicate name; `replace` requires an existing name and equal shape; `upsert` replaces an existing name of equal shape or appends a new name; `load` requires every incoming name to exist in the target with the same shape and preserves order and frozen flags; `merge` rejects colliding names.
- `freeze` and `unfreeze` require an existing name; unknown names read as not frozen; `trainable` filters to non-frozen entries.
- `bind` creates tracked leaves for every entry, frozen or not; `gradientsOf` answers one gradient per entry, zero for parameters the output did not reach, with zero shaped and typed like the parameter.
- Duplicate or missing names fail with `InvalidArgument`; shape mismatches fail with `ShapeMismatch`.

### Linkage

- **Requires:** [[Backward engine]], [[Tape]], [[Create]], [[Shape]], [[Tensor]], [[Error]].
- **Consumed by:** [[Modules.Kit]], [[Modules.Compose]], [[Layers]], [[Attention]], [[Recurrent]], `Kit.Optim`.

## Algorithm

1. `empty` builds an empty order array, empty tensor map, and empty frozen set.
2. `insert` checks absence, appends the name, inserts the tensor.
3. `replace` checks presence and equal shape, inserts the tensor keeping order and frozen set.
4. `upsert` delegates to `replace` when present and to `insert` otherwise.
5. `load` requires every incoming entry to exist in the target with an equal shape; other target entries stay unchanged.
6. `merge` inserts every entry and frozen name of the right store into a copy of the left store, rejecting collisions.
7. `count` sums element counts over every stored tensor.
8. `bind` walks order, creates a tracked leaf per tensor on the threaded tape, and records the variable by name.
9. `gradientsOf` walks order, reads the bound variable, reads its gradient or zero, and inserts into a fresh store.

## Negative Logic (Prohibited Paths)

- Do NOT lose frozen flags on parameter updates; optimizers and commits preserve them.
- Do NOT treat frozen buffers as optimizer targets; `trainable` filters them out.
- Do NOT silently drop unreached parameters in `gradientsOf`; zero is explicit.
- Do NOT overwrite a parameter with a differently shaped tensor.

## Edge Cases

- `load` with an empty incoming store succeeds unchanged.
- `merge` of two stores with the same name fails with `InvalidArgument` before constructing anything.
- `upsert` on a new name appends it unfrozen; `Modules.Kit.commit` freezes newly introduced buffer names.
- Zero-element tensors count as zero scalar parameters and still receive a shaped zero gradient.

## Depth

DEPTH DEEP. The module owns naming, freezing, binding, and gradient collection. Deletion test: modules, optimizers, and training loops would each invent a parameter container with different freeze and gradient rules.

## Grill Log

- **Q:** Why is freezing a set of names inside the store? **A:** Freezing is a property of the state dictionary that both optimizers and modules must agree on. _Rationale:_ a store is the single truth for which tensors are parameters and which are frozen. _Rejected:_ filters supplied separately to the optimizer, which drift from the model. **RESOLVED**
- **Q:** Why bind parameters as tracked leaves even when frozen? **A:** Frozen parameters still participate in the forward graph as constants; marking them tracked lets buffers be read uniformly. _Rationale:_ optimizers skip frozen names by filtering the store; extra gradients are harmless. _Rejected:_ a second untracked binder for buffers. **RESOLVED**
- **Q:** Why return zero gradients for unreached parameters? **A:** Training loops expect a gradient for every parameter each step. _Rationale:_ zero is the honest derivative of an unused parameter and keeps optimizer steps uniform. _Rejected:_ omitting the name. **RESOLVED**

## Variants

- Earlier stores held only order and tensors; the frozen set was added with module support. Rejected: a separate frozen-name array passed at call sites.

## Referenced by

[[Modules.Kit]] · [[Modules.Compose]] · [[Layers/Linear]] · [[Layers/Embedding]] · [[Layers/Conv]] · [[Layers/Norm]] · [[src/Kit/Peft/Adapters/Prefix]] · [[src/Kit/Serving/Models/Catalog]]
