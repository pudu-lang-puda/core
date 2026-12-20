---
type: module
path: "@root/src/Kit/Core/Constants/Limits.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, constants, core, limits]
aliases: [Limits, tensor-limits]
---

# Limits

> `@Kit.Core.Constants.Limits`: the bounds every tensor description must stay within.

## Purpose

Fixes the two ceilings that protect the package from untrusted shape metadata: the largest element count one tensor may describe, and the largest rank. The shape module enforces them before anything is allocated.

## Interface

### Signatures

```pudu
export const MAX_ELEMENTS: Int = 1_099_511_627_776
export const MAX_RANK: Int = 32
```

### Governance

- `MAX_ELEMENTS` is 2 to the power 40 elements. A shape whose element count exceeds it is refused before allocation.
- `MAX_RANK` is 32 axes. A shape with more axes is refused before its extents are read.
- Both bounds are inclusive ceilings on accepted input. A value equal to the bound is accepted.

### Linkage

- **Requires:** none.
- **Consumed by:** [[Shape]] (`@root/wiki/src/Kit/Core/Types/Shape.md`), which imports the module as `Limits`.

## Algorithm

1. The shape validator reads `MAX_RANK` and compares the axis count against it.
2. For each extent, the validator checks that the running product times the extent stays within `MAX_ELEMENTS`. It compares `total` with `MAX_ELEMENTS / extent` before multiplying, so no product is formed that could overflow.
3. Only a shape that passes both checks is allowed to reach an allocator.

## Negative Logic (Prohibited Paths)

- Do NOT allocate storage from a shape before the validator has accepted it.
- Do NOT raise either limit for a single call. Limits are package-wide properties.
- Do NOT treat `MAX_ELEMENTS` as a byte budget. It bounds elements, not bytes.

## Edge Cases

- A rank of exactly 32 is accepted; 33 is refused with `InvalidArgument`.
- A product of exactly `MAX_ELEMENTS` is accepted; one more element is refused with `ResourceExhausted`.
- At the largest element count, a high-width dtype can still demand far more bytes than any process holds. This module does not bound bytes; the memory account and the allocator own that concern.

## Depth

DEPTH SHALLOW by design. A constants leaf whose only job is to name the two ceilings. Changing a value changes the trust boundary, so the values are reviewed as public contract.

## Grill Log

- **Q:** Why 2 to the power 40 elements?
  **A:** `MAX_ELEMENTS` is 2^40. _Rationale:_ the value is exactly representable in binary64 and leaves headroom under the signed 64-bit range for the divide-first overflow guard. _Rejected:_ 2^63, which leaves no guard margin. **RESOLVED**
- **Q:** Why cap rank at 32?
  **A:** `MAX_RANK` is 32. _Rationale:_ stride and render work grow with rank, and untrusted metadata must not choose that cost without bound. _Rejected:_ unbounded rank. **RESOLVED**
- **Q:** Are the limits checked before allocation?
  **A:** Yes, always. _Rationale:_ an allocation sized from untrusted metadata is the attack the limits exist to stop. _Rejected:_ checking after allocation, which has already spent the memory. **RESOLVED**

## Variants

- Rejected: per-tensor limits supplied by callers. A caller could then lift the protection that the package promises globally.

## Referenced by

[[Shape]]
