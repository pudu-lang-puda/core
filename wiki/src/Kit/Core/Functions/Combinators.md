---
type: module
path: "@root/src/Kit/Core/Functions/Combinators.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, functions, core, combinators, deep]
aliases: [Combinators, Kit.Core.Functions.Combinators]
---

# Combinators

> `@Kit.Core.Functions.Combinators`: reusable higher-order function builders, predicate algebra, callback chaining, and pure/fallible collection pipelines built over `Kit.Core.Functions.Callback`.

## Purpose

Eliminates repeated closure boilerplate, manual `for` accumulation loops, and ad-hoc predicate composition across units by supplying canonical combinators typed exclusively with `Kit.Core.Functions.Callback` role aliases.

## Interface

### Signatures

```pudu
export fn noop() -> Callback
export fn ignore[A]() -> CallbackOf[A]
export fn identity[T]() -> Transform[T]
export fn constant[T](value: T) -> Thunk[T]
export fn compose[A, B, C](first: Mapper[A, B], second: Mapper[B, C]) -> Mapper[A, C]
export fn composeTransform[T](first: Transform[T], second: Transform[T]) -> Transform[T]
export fn pipe[T](initial: T, steps: &Array[Transform[T]]) -> T
export fn tryPipe[T, E](initial: T, steps: &Array[TryTransform[T, E]]) -> Result[T, E]
export fn negate[T](pred: Predicate[T]) -> Predicate[T]
export fn both[T](left: Predicate[T], right: Predicate[T]) -> Predicate[T]
export fn either[T](left: Predicate[T], right: Predicate[T]) -> Predicate[T]
export fn allOf[T](preds: &Array[Predicate[T]]) -> Predicate[T]
export fn anyOf[T](preds: &Array[Predicate[T]]) -> Predicate[T]
export fn chainCallbacks(first: Callback, second: Callback) -> Callback
export fn chainCallbacksOf[A](first: CallbackOf[A], second: CallbackOf[A]) -> CallbackOf[A]
export fn fold[Acc, T](items: &Array[T], initial: Acc, step: Reducer[Acc, T]) -> Acc
export fn tryFold[Acc, T, E](items: &Array[T], initial: Acc, step: TryBiMapper[Acc, T, Acc, E]) -> Result[Acc, E]
export fn mapAll[I, O](items: &Array[I], mapper: Mapper[I, O]) -> Array[O]
export fn tryMapAll[I, O, E](items: &Array[I], mapper: TryMapper[I, O, E]) -> Result[Array[O], E]
export fn filterBy[T](items: &Array[T], pred: Predicate[T]) -> Array[T]
export fn findBy[T](items: &Array[T], pred: Predicate[T]) -> Option[T]
export fn countBy[T](items: &Array[T], pred: Predicate[T]) -> Int
export fn allMatch[T](items: &Array[T], pred: Predicate[T]) -> Bool
export fn anyMatch[T](items: &Array[T], pred: Predicate[T]) -> Bool
export fn zipWith[A, B, O](left: &Array[A], right: &Array[B], combine: BiMapper[A, B, O]) -> Array[O]
export fn tryCompose[A, B, C, E](first: TryMapper[A, B, E], second: TryMapper[B, C, E]) -> TryMapper[A, C, E]
export fn partitionBy[T](items: &Array[T], pred: Predicate[T]) -> (Array[T], Array[T])
```

### Governance

- Lives in the lowest `Functions` tier of `core` and imports only [[Callback]].
- Every signature uses named role aliases from [[Callback]]; no inline arrow types appear in any public signature.
- Fallible combinators (`tryPipe`, `tryFold`, `tryMapAll`) short-circuit immediately on the first `Err` without executing remaining steps.
- Predicate combinators (`both`, `either`, `allOf`, `anyOf`, `allMatch`, `anyMatch`) short-circuit left-to-right.

### Linkage

- **Requires:** [[Callback]]
- **Consumed by:** [[CoreTest]] and any higher-layer unit composing callbacks, predicates, or fallible pipelines.

## Algorithm

1. Constant/identity builders (`noop`, `ignore`, `identity`, `constant`) return minimal closures matching their [[Callback]] role.
2. Pipeline combinators (`compose`, `composeTransform`, `pipe`, `tryPipe`) apply transforms in left-to-right order, threading state purely and stopping on the first `Err` in `tryPipe`.
3. Predicate combinators (`negate`, `both`, `either`, `allOf`, `anyOf`) evaluate predicates over borrowed values `&T` with left-to-right short-circuiting.
4. Collection combinators (`fold`, `tryFold`, `mapAll`, `tryMapAll`, `filterBy`, `findBy`, `countBy`, `allMatch`, `anyMatch`) traverse input arrays in index order without mutating inputs.

## Negative Logic (Prohibited Paths)

- Do NOT import `Kit.Core.Errors` or higher tiers here; keeping `Combinators` generic over `E` lets it remain in the lowest `Functions` tier.
- Do NOT write inline arrow types in public signatures; use [[Callback]] aliases.
- Do NOT continue executing remaining steps after an `Err` in `tryPipe`, `tryFold`, or `tryMapAll`.

## Edge Cases

- `pipe(x, &[])` and `tryPipe(x, &[])` return `x` and `Ok(x)` respectively.
- `allOf(&[])` and `allMatch(&[], pred)` return `true` (vacuous truth); `anyOf(&[])` and `anyMatch(&[], pred)` return `false`.
- `findBy` returns `None` when no element satisfies `pred`.

## Depth

DEPTH status DEEP. Centralizes function composition, predicate algebra, callback chaining, and fallible collection pipelines in one zero-dependency tier-0 module.

## Grill Log

- **Q:** Why keep `Combinators` in a separate file from `Callback` instead of merging them?
  **A:** `Callback` remains a zero-import type-only module, while `Combinators` owns runtime higher-order functions built on those aliases. _Rationale:_ callers that only need type aliases pay zero runtime/lowering cost, and the separation preserves single responsibility. _Rejected:_ mixing runtime combinators into the pure type-alias module. **Status:** RESOLVED

- **Q:** Why parameterize fallible combinators over generic `E` instead of `KitError`?
  **A:** Keeping `Combinators` in the `Functions` tier (below `Errors`) allows `Errors`, `Validation`, and every higher unit to use them without breaking the folder-tier DAG gate. _Rationale:_ generic `E` works for `KitError` and any domain error type alike. _Rejected:_ moving `Combinators` above `Errors`. **Status:** RESOLVED

## Variants

- Rejected: separate `Predicate.pudu`, `Pipeline.pudu`, and `Fold.pudu` micro-files for 3-line helpers (would fragment shallow modules unnecessarily).

## Referenced by

- [[src/Kit/Core/_MOC|Core]]
- [[Callback]]
