---
type: module
path: "@root/src/Kit/Core/Types/Shape.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, types, core, shape]
aliases: [Shape, extents]
---

# Shape

> `@Kit.Core.Types.Shape`: extents, row-major strides, broadcasting, and axis normalization.

## Purpose

Owns every computation on a shape as a plain array of extents: validating untrusted metadata, element counts, row-major strides, broadcast results, broadcast strides for reads, axis normalization, and the row-major predicate. Shapes enter from outside the package, so validation is the gate for everything else here.

## Interface

### Signatures

```pudu
export fn render(shape: &Array[Int]) -> Str
export fn count(shape: &Array[Int]) -> Int
export fn validate(shape: &Array[Int]) -> Result[Int, KitError]
export fn rowMajor(shape: &Array[Int]) -> Array[Int]
export fn broadcast(left: &Array[Int], right: &Array[Int]) -> Result[Array[Int], KitError]
export fn broadcastStrides(shape: &Array[Int], strides: &Array[Int], target: &Array[Int]) -> Result[Array[Int], KitError]
export fn normalizeAxis(axis: Int, rank: Int) -> Result[Int, KitError]
export fn isRowMajor(shape: &Array[Int], strides: &Array[Int]) -> Bool
```

### Governance

- A shape read from outside the package passes `validate` before `count`, `rowMajor`, or any allocation. `count` and `rowMajor` assume a validated shape and do no overflow checks of their own.
- Every refusal is an `KitError` built through `Error.fail`. Kinds used here are `InvalidArgument`, `ResourceExhausted`, `ShapeMismatch`, and `OutOfBounds`.
- Limits come from [[Limits]] (`@root/wiki/src/Kit/Core/Constants/Limits.md`) only.

### Linkage

- **Requires:** [[Limits]] (`@root/wiki/src/Kit/Core/Constants/Limits.md`), [[Error]] (`@root/wiki/src/Kit/Core/Errors/Error.md`).
- **Consumed by:** none inside the audited set.

## Algorithm

1. `validate(shape)`: if the axis count exceeds `MAX_RANK`, refuse with `InvalidArgument`.
2. For each extent in order: a negative extent is refused with `InvalidArgument`.
3. If the extent is positive and `total` exceeds `MAX_ELEMENTS / extent`, refuse with `ResourceExhausted`. The comparison comes before the multiply.
4. Otherwise multiply `total` by the extent.
5. Return `Ok(total)`.
6. `broadcast(left, right)`: take the larger rank. For each axis from the front, read each operand's extent aligned from the back, with a missing extent counted as one. Equal extents, or a right extent of one, keep the left value; a left extent of one takes the right value; any other pair refuses with `ShapeMismatch`.
7. `broadcastStrides`: leading target axes read stride zero. A matching axis reads the stored stride. An axis of extent one stretched to the target reads stride zero. Any other mismatch refuses with `ShapeMismatch`.
8. `rowMajor`: build strides from the last axis backward, each stride being the product of the extents after it.
9. `normalizeAxis(axis, rank)`: a negative axis adds the rank once. A result outside `[0, rank)` refuses with `OutOfBounds`.
10. `isRowMajor`: walk axes from the back, skip axes of extent one, and require each stride to equal the running product.

## Negative Logic (Prohibited Paths)

- Do NOT allocate from an extent list before `validate` returns `Ok`.
- Do NOT multiply extents first and compare afterward. The overflow would already have happened.
- Do NOT broadcast with a silent fallback. Incompatible extents always refuse with `ShapeMismatch`.
- Do NOT accept a negative axis beyond one wrap from the back.

## Edge Cases

- The empty shape is a scalar: `count` is one, `rowMajor` is empty, `broadcast` with it returns the other operand.
- A zero extent validates with a total of zero and is not refused. `broadcast` against an extent of one yields zero.
- `isRowMajor` ignores axes of extent one, so a shape with a size-one axis accepts any stride there.
- `normalizeAxis` on a rank-zero shape refuses every axis with `OutOfBounds`.
- `render` prints `[]` for the scalar shape.

## Depth

DEPTH DEEP. Eight operations on one representation, with the untrusted-input gate in one function. Deletion test: removing the module leaves the bounds, the overflow guard, and the broadcast rule duplicated in every tensor operation.

## Grill Log

- **Q:** How is the element count guarded against overflow?
  **A:** A divide-first comparison: refuse when `total` exceeds `MAX_ELEMENTS / extent` before multiplying. _Rationale:_ the check is exact for positive integers and never forms the overflowing product. _Rejected:_ multiplying and checking afterward, which has already overflowed. **RESOLVED**
- **Q:** When are limits checked relative to allocation?
  **A:** Always before. _Rationale:_ allocation size comes from untrusted metadata. _Rejected:_ lazy checks during fill. **RESOLVED**
- **Q:** Should axes accept negative indices?
  **A:** Yes, one wrap from the back, as `normalizeAxis` documents. _Rationale:_ trailing-axis addressing is the common caller form. _Rejected:_ positive-only axes, which force callers to compute rank arithmetic. **RESOLVED**
- **Q:** What does broadcasting do with an extent of one against zero?
  **A:** It takes the zero. _Rationale:_ a stretched axis of extent one carries the other operand's extent, including zero. _Rejected:_ refusing zero-extent broadcasts, which would block valid empty tensors. **RESOLVED**

## Variants

- Rejected: a dedicated shape record carrying a cached element count. The count would have to be kept in sync with the array on every edit, and an untrusted record could carry a stale count.

## Referenced by

None inside the audited set.
