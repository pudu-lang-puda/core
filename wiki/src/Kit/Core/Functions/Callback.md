---
type: module
path: "@root/src/Kit/Core/Functions/Callback.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, functions, core, callback]
aliases: [Callback, function-aliases]
---

# Callback

> `@Kit.Core.Functions.Callback`: the shared function type aliases that every hook, kernel, reducer, key, and stream draw names by role.

## Purpose

Gives the whole package one spelling for each function shape it passes around. A function type never appears inline in a signature, a record field, or a table; each shape has a named alias here, and every unit imports the alias. A change to a shape is made once, in this module.

## Interface

### Signatures

```pudu
export type Callback = fn() -> ()
export type CallbackOf[A] = fn(A) -> ()
export type Callback2[A, B] = fn(A, B) -> ()
export type Thunk[T] = fn() -> T
export type Transform[T] = fn(T) -> T
export type Combine[T] = fn(T, T) -> T
export type Mapper[I, O] = fn(I) -> O
export type BiMapper[A, B, O] = fn(A, B) -> O
export type Reducer[Acc, T] = fn(Acc, T) -> Acc
export type Equality[T] = fn(&T, &T) -> Bool
export type Comparator[T] = fn(&T, &T) -> Int
export type Pairwise[T, R] = fn(&T, &T) -> R
export type Predicate[T] = fn(&T) -> Bool
export type Projection[S, R] = fn(&S) -> R
export type KeyOf[T] = fn(&T) -> Str
export type Gate[T] = Mapper[T, Bool]
export type TryThunk[T, E] = fn() -> Result[T, E]
export type TryMapper[I, O, E] = fn(I) -> Result[O, E]
export type TryBiMapper[A, B, O, E] = fn(A, B) -> Result[O, E]
export type TryTransform[T, E] = fn(T) -> Result[T, E]
export type TryProjection[S, R, E] = fn(&S) -> Result[R, E]
export type TryPredicate[T, E] = fn(&T) -> Result[Bool, E]
export type OptMapper[I, O] = fn(I) -> Option[O]
export type OptProjection[S, R] = fn(&S) -> Option[R]
export type Opener = Thunk[Callback]
```

### Governance

- Each alias names the role of the function it stands for, not its arrow form. A reader picks the alias by asking what the function does for its caller.
- Aliases are generic over the value types they carry; they add no behaviour and no runtime cost beyond the arrow type they name.
- Units import aliases with `import Kit.Core.Functions.Callback {Name}`. No unit restates an arrow type that an alias already covers.
- The module imports nothing. It is the lowest tier of the core unit, so every module in the package may import it.
- A callback that fails with the package error uses the `Attempt`, `AttemptOn`, and `AttemptWith` templates of [[Error]]. This module never names `KitError`; the templates supply it.

### Linkage

- **Requires:** none.
- **Consumed by:** [[Rules]] (`check` selector and predicate), [[Elementwise]] (lane kernels, scalar definitions, unary lane kernels), [[Reduce]] (row reducers), [[Stream]] (`many` draw).

## Algorithm

This module declares types only. Each alias is resolved at the point of use by the type checker; no code runs here.

1. A unit that passes a pure value-to-value function names `Transform` or `Mapper`.
2. A unit that passes a two-argument operator over values of one type names `Combine`. A two-argument kernel that reads two borrowed values and yields a result names `Pairwise`.
3. A unit that reads a derived value from a borrowed source names `Projection`. A reader of a borrowed value with a boolean answer names `Predicate`.
4. A unit that produces a value on demand names `Thunk`. A side-effect-only callback names `Callback` or `CallbackOf`.

## Negative Logic (Prohibited Paths)

- Do NOT write an arrow type (`fn(...) -> R`) inside a signature, a record field, or a table. Import the alias that names its role.
- Do NOT add an alias that no unit uses. Each alias must name a role some unit needs today.
- Do NOT give an alias a body or an import. The module stays a list of types.
- Do NOT import a unit's own types here; that would place this tier above the units that depend on it.

## Edge Cases

- `Opener` is an alias of an alias. It is `Thunk[Callback]`, so an opener is a thunk whose result is a callback.
- `Equality` and `Pairwise` have the same arrow shape. They are kept apart because a comparator decides equality and a pairwise kernel produces a result; the role decides which one a unit names.
- `Combine[T]` is `Transform`-shaped over two inputs; a unit with one input uses `Transform`.

## Depth

DEPTH SHALLOW in the metric sense, by design. Twelve aliases with no logic. Deletion test: removing the module restores the inline arrow forms in every hook, kernel, reducer, and draw signature, and each unit would spell its own copy.

## Grill Log

- **Q:** Why never inline a function type in a signature, field, or table?
  **A:** Each function shape names its role in one place, and every unit imports the alias. _Rationale:_ a reader sees what a parameter does from its name, and a change to a shape is made once for the whole package and for units added later. _Rejected:_ inline arrow types in each signature (the same shape is restated in many units and drifts apart). **Status:** RESOLVED

- **Q:** Why were `Combine` and `Pairwise` added?
  **A:** Two-argument operators and borrowed two-argument kernels had no alias, so units spelled them inline. `Combine` names a value-joining operator over one type; `Pairwise` names a read of a result from two borrowed values. _Rationale:_ both shapes appear in elementwise kernels, and naming them keeps the lane kernel and the scalar definition readable side by side. _Rejected:_ reusing `Transform` or `Projection` for two-argument shapes (the arity would be hidden in the role name). **Status:** RESOLVED

- **Q:** Why is this module in the lowest tier of the core unit?
  **A:** Its aliases depend on nothing, and every module may need one. _Rationale:_ placing it at the bottom lets validation, numeric, and tensor modules import it without breaking the tier gate. _Rejected:_ placing it beside the validation rules, which would prevent the numeric tier from importing it. **Status:** RESOLVED

- **Q:** Why add `TryMapper`, `TryBiMapper`, `TryTransform`, `Gate`, and `Reducer` aliases here?
  **A:** Over a dozen modules repeated `Mapper[X, Fallible[Y]]` and `Orchestrator` spelled `fn(Str, Str) -> Fallible[Str]` inline. Naming fallible, two-argument, gate, and reducer roles in `Callback` eliminates every repeated arrow/Result signature across the package. _Rejected:_ keeping repeated `Mapper[I, Fallible[O]]` boilerplate in every unit. **Status:** RESOLVED

## Variants

- A single generic arrow alias used everywhere: rejected, since the role name is what makes a signature readable.
- Per-unit alias modules: rejected, since two units would then declare the same shape under different names.

## Referenced by

- [[Rules]]
- [[Elementwise]]
- [[Reduce]]
- [[Stream]]
- [[Combinators]]
- [[Orchestrator]]
- [[src/Kit/Core/_MOC|Core]]
- [[grammar/pudu]]
