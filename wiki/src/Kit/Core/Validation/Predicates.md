---
type: module
path: "@root/src/Kit/Core/Validation/Predicates.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, validation, core, predicates]
aliases: [Predicates, shared-predicates]
---

# Predicates

> `@Kit.Core.Validation.Predicates`: the predicates every unit's validators compose.

## Purpose

Holds the two predicates reused across units: a text check that rejects blank input and an inclusive integer range check. Keeping them in one module means every unit applies the same meaning of "empty" and "within bounds".

## Interface

### Signatures

```pudu
export fn isNonEmptyText(text: Str) -> Bool
export fn isWithin(value: Int, low: Int, high: Int) -> Bool
```

### Governance

- Predicates are pure, total, and take no context. They return a boolean for every input.
- Units compose these predicates through the [[Rules]] module (`@root/wiki/src/Kit/Core/Validation/Rules.md`); they do not define private copies.

### Linkage

- **Requires:** none.
- **Consumed by:** [[Rules]] (`@root/wiki/src/Kit/Core/Validation/Rules.md`) composes predicates; units that validate text or ranges pass these as the `predicate` of a `check`.

## Algorithm

1. `isNonEmptyText(text)` trims whitespace from both ends and returns true when anything remains.
2. `isWithin(value, low, high)` returns true when `low <= value <= high`, with both ends included.

## Negative Logic (Prohibited Paths)

- Do NOT treat whitespace-only text as present. Names and identifiers must carry visible characters.
- Do NOT add side effects or reads of package state to a predicate.
- Do NOT define a half-open range here. Callers that need one compose it from these predicates.

## Edge Cases

- `isNonEmptyText("")` and `isNonEmptyText("   ")` are both false.
- `isWithin(v, low, high)` with `low > high` is false for every value; the range is empty.
- `isWithin` accepts both endpoints, matching the inclusive `MAX_RANK` bound in [[Limits]] (`@root/wiki/src/Kit/Core/Constants/Limits.md`).

## Depth

DEPTH SHALLOW. Two pure predicates. Their value is the shared meaning of "blank" and "within", which is cheap to keep in one place.

## Grill Log

- **Q:** Should whitespace-only text count as empty?
  **A:** Yes. _Rationale:_ names and identifiers with no visible characters are not usable and cause confusing downstream failures. _Rejected:_ a length-zero check, which lets blank padding through. **RESOLVED**
- **Q:** Should ranges be inclusive or half-open?
  **A:** Inclusive at both ends. _Rationale:_ the package's bounds, such as the maximum rank, are stated as values accepted; half-open ranges would require callers to subtract one. _Rejected:_ half-open ranges in the shared module. **RESOLVED**
- **Q:** Should the predicates live beside the rule composer?
  **A:** No, they are a separate module so the composer depends on them, not the reverse. _Rationale:_ predicates have no dependency, which keeps the validation tier acyclic. _Rejected:_ defining them inside [[Rules]]. **RESOLVED**

## Variants

- Rejected: a richer text predicate with a maximum length. Length policy differs per unit and belongs in the unit's rule.

## Referenced by

[[Rules]]
