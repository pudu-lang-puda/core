---
type: module
path: "@root/src/Kit/Metrics/Accounting/Memory.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metrics, accounting, memory]
aliases: [Memory, memory-account]
---

# Memory

> `@Kit.Metrics.Accounting.Memory`: memory accounting by category, with the bytes held, the peak reached, and the allocation count.

## Purpose

Tracks memory by what it is spent on: weights, activations, gradients, optimizer state, temporaries, and inference cache. For each category it reports bytes held now, the highest value reached, and the number of allocations. Refused allocations are counted separately so a report shows both what was granted and what was turned away.

## Interface

### Signatures

```pudu
export type Category =
  | Weights
  | Activations
  | Gradients
  | OptimizerState
  | Temporaries
  | InferenceCache

export const CATEGORIES: Array[Category] = [Weights, Activations, Gradients, OptimizerState, Temporaries, InferenceCache]

export type Account = { held: Map[Category, Int], peak: Map[Category, Int], allocations: Map[Category, Int], failures: Int }

export type Line = { name: Str, held: Int, peak: Int, allocations: Int }

export fn empty() -> Account
export fn allocate(account: &Account, category: Category, bytes: Int) -> Account
export fn release(account: &Account, category: Category, bytes: Int) -> Account
export fn refused(account: &Account) -> Account
export fn held(account: &Account, category: Category) -> Int
export fn total(account: &Account) -> Int
export fn report(account: &Account) -> Array[Line]
export fn nameOf(category: Category) -> Str
```

### Governance

- Accounts are values. Every update answers a new account; the input is not mutated.
- The report lists one row per category in `CATEGORIES` order, so output is stable across runs.
- Category names in the report are the lowercase, hyphenated names held in the name table.
- This module records bytes; it does not allocate them. Allocators report through `allocate` and `release`.

### Linkage

- **Requires:** none.
- **Consumed by:** none inside the audited set. Allocators and report writers are outside this set.

## Algorithm

1. `empty()` returns an account with empty maps and zero failures.
2. `allocate(account, category, bytes)`:
   1. `now` is the held bytes for the category plus `bytes`.
   2. `peak` is `now` when it exceeds the stored peak; otherwise the stored peak stays.
   3. Store `now` as held, `peak` as peak, and increment the allocation count by one.
3. `release(account, category, bytes)`:
   1. `left` is the held bytes minus `bytes`.
   2. Store `left`, or zero when `left` is negative. The peak is not changed.
4. `refused(account)` increments `failures` and changes nothing else.
5. `total(account)` sums held bytes over `CATEGORIES`.
6. `report(account)` builds one `Line` per category, in order, from the held, peak, and allocation maps.
7. `read` returns the stored value for a category, or zero when the category has no entry.

## Negative Logic (Prohibited Paths)

- Do NOT lower a peak on release. The peak is a high-water mark.
- Do NOT let held bytes go below zero. A release larger than the holding floors at zero.
- Do NOT record a refused allocation as held. Refusals increment `failures` only.
- Do NOT mutate an account in place. Every operation answers a new value.
- Do NOT key accounting by a string. Categories are the enum.

## Edge Cases

- Releasing more than is held reports zero for that category. This masks a double release; callers that need to detect one must compare against `held` before releasing.
- A negative `bytes` to `allocate` reduces held bytes and does not raise the allocation count's meaning; callers should release instead.
- A category never touched reads as zero in `held`, `peak`, `allocations`, and every report row.
- `total` counts held bytes at the time of the call, not the peak across categories.

## Depth

DEPTH DEEP. Six operations over one value type, with the high-water and floor rules in one place. Deletion test: removing the module leaves every allocator writing its own counters, and the peak rule would be implemented inconsistently.

## Grill Log

- **Q:** Why account by category rather than by total?
  **A:** Categories are what a memory budget is spent on, so the report answers where the bytes are. _Rationale:_ a total hides whether weights or temporaries dominate. _Rejected:_ a single running total. **RESOLVED**
- **Q:** Should release floor at zero or raise an error?
  **A:** Floor at zero. _Rationale:_ accounting runs on the release path, which must not fail; a floor keeps the account usable and the double release is visible through `held`. _Rejected:_ an error on underflow, which would make the release path fallible. **RESOLVED**
- **Q:** Should a refused allocation change held bytes?
  **A:** No. It increments the failure count only. _Rationale:_ held bytes must reflect memory that exists; a refusal does not. _Rejected:_ recording refused bytes as held, which would inflate every later peak. **RESOLVED**
- **Q:** Should the peak fall when memory is released?
  **A:** No. The peak is the high-water mark for the account. _Rationale:_ capacity planning needs the worst case, not the current level. _Rejected:_ tracking the current level as the peak. **RESOLVED**

## Variants

- Rejected: a mutable counter object. Values make each report a snapshot and avoid races between an allocator and a reporter.

## Referenced by

None inside the audited set.
