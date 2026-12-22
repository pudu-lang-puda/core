---
type: module
path: "@root/src/Kit/Tensor/Layout/View.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, layout, deep]
aliases: [View, Kit.Tensor.Layout.View]
---

# View

> /** @Kit.Tensor.Layout.View — reshape, transpose, permute, slice, expand */

## Purpose

Re-reads a tensor's storage under new shape, stride, or offset. Every operation here is metadata-only except `reshape`, which copies only when the source is not contiguous. The module promises that index arithmetic is validated before any metadata changes, so a rejected request leaves the input untouched.

## Interface

### Signatures

```pudu
export fn reshape(tensor: &Tensor, target: &Array[Int]) -> Result[Tensor, KitError]
export fn flatten(tensor: &Tensor) -> Result[Tensor, KitError]
export fn permute(tensor: &Tensor, order: &Array[Int]) -> Result[Tensor, KitError]
export fn transpose(tensor: &Tensor, first: Int, second: Int) -> Result[Tensor, KitError]
export fn slice(tensor: &Tensor, axis: Int, start: Int, stop: Int, step: Int) -> Result[Tensor, KitError]
export fn select(tensor: &Tensor, axis: Int, index: Int) -> Result[Tensor, KitError]
export fn unsqueeze(tensor: &Tensor, axis: Int) -> Result[Tensor, KitError]
export fn squeeze(tensor: &Tensor) -> Tensor
export fn expand(tensor: &Tensor, target: &Array[Int]) -> Result[Tensor, KitError]
export fn t(tensor: &Tensor) -> Result[Tensor, KitError]
export fn clampIndex(index: Int, size: Int) -> Int
```

### Governance

- Results share lanes with the input except where a copy is stated (`reshape` on a non-contiguous source).
- `clampIndex(index, size)` is the position that a slice bound stands for. A negative index counts from the end, and the result lies in `[0, size]`. `slice` and the recorded `sliceAxis` in Autograd both use it, so the forward value and the gradient read the same positions.
- Axis arguments accept negative values, normalized by `Shape.normalizeAxis`.
- Invalid requests return `InvalidArgument`, `ShapeMismatch`, or `OutOfBounds`; none mutate the input.

### Linkage

- **Requires:** [[Error]], [[Shape]] (axis normalization, broadcast strides, validation), [[Tensor]] (record, contiguity, copy)
- **Consumed by:** [[Elementwise]] (operand stretching through `expand`), [[Reduce]] (axis movement through `permute`), [[Linalg]] (batch expansion and transpose), [[Join]] (inverse permutation, axis insertion, slicing)

## Algorithm

1. **Reshape.** Infer at most one `-1` extent from the remaining element count. Reject a non-divisible total, a second hole, or a product mismatch. If the source is not contiguous, copy it to dense first. Return a copy of the record with the new shape and row-major strides; offset and lanes are kept.
2. **Permute.** Validate the order length against rank. For each axis, normalize it, reject repeats, and collect the matching shape and stride entries.
3. **Transpose.** Build the identity order over the axes, swap the two entries, and delegate to `permute`.
4. **Slice.** Reject non-positive steps. Normalize the axis, clamp both bounds into the extent, compute the length as the ceiling of the span over the step, scale the axis stride by the step, and advance the offset to the start.
5. **Select.** Resolve a negative index, bounds-check it, drop the axis from shape and strides, and advance the offset by index times the axis stride.
6. **Unsqueeze.** Insert an extent-one axis. Its stride is the stride-times-extent of the axis it precedes, or one when appended, so the new axis is a valid row-major step.
7. **Squeeze.** Drop every extent-one axis and its stride. Infallible.
8. **Expand.** Validate the target, then compute broadcast strides (zero on stretched axes). No element is copied.
9. **Matrix transpose.** Require rank two or more and transpose the last two axes.

## Negative Logic (Prohibited Paths)

- Do NOT call `reshape` and assume a view: on a non-contiguous source it returns a copy.
- Do NOT pass a zero or negative slice step. It is rejected, but callers must not rely on a default.
- Do NOT write through a view as if it were a copy. Views share lanes with their source.
- Do NOT bypass `expand` to stretch axes by hand. Broadcast strides must come from `Shape.broadcastStrides`.
- Do NOT use `squeeze` to remove a specific axis. It removes every extent-one axis.

## Edge Cases

- `reshape` with a `-1` extent and a zero known product is rejected rather than dividing by zero.
- `reshape` of a zero-element tensor with a `-1` extent is rejected when the known product is zero.
- `slice` with `start` beyond `stop` produces extent zero, not an error.
- `select` on an extent-zero axis fails with `OutOfBounds` for every index.
- `unsqueeze` at the rank position appends an axis with stride one.
- `expand` to a shape whose axis is not one and not equal to the source extent fails in the broadcast stride step.

## Depth

DEPTH status DEEP. Ten public operations reduce to one private helper (`inferExtent`) and one exported helper (`clampIndex`), which the recorded slice in Autograd also uses. Callers express layout intent without touching stride arithmetic. Deletion test: removing the module forces every kernel to repeat axis normalization and stride scaling.

## Grill Log

- **Q:** Should `reshape` always copy so that its result is dense?
  **A:** No. Copy only when the source is not contiguous, because the common case (reshape of a fresh tensor or a row-major slice) is free. _Rationale:_ shape-only changes are the cheapest operation in the tensor unit and callers chain them. _Rejected:_ always copying (adds a full pass to every reshape). **Status:** RESOLVED

- **Q:** Should `slice` reject out-of-range bounds or clamp them?
  **A:** Clamp, following range semantics over the extent. Negative bounds count from the end. _Rationale:_ it matches the range convention used by the rest of the language. _Rejected:_ erroring on out-of-range bounds (forces every caller to pre-clamp). **Status:** RESOLVED

- **Q:** Should `permute` and `transpose` validate before mutating anything?
  **A:** Yes. All validation returns before a new record is built, so a failure leaves nothing partially constructed. _Rationale:_ records are values; a half-built result has no owner to clean it up. _Rejected:_ building in place and checking afterward (no in-place state exists to roll back). **Status:** RESOLVED

- **Q:** Should `squeeze` take an axis argument?
  **A:** No. The current signature removes every extent-one axis, which is the only use in the unit. Adding an axis form is deferred until a caller needs it. _Rationale:_ no caller exists; unused variants are dead surface. _Rejected:_ an optional axis parameter now (unused). **Status:** RESOLVED

- **Q:** Why export `clampIndex` rather than keep it private?
  **A:** The recorded slice in Autograd must resolve bounds exactly as the forward slice does. A second resolution rule would let a negative or overlong bound produce a gradient on different positions from the value. _Rationale:_ one definition of a bound's position. _Rejected:_ a copy of the rule in `Autograd`. **RESOLVED**

## Variants

- `reshape` with copy-on-noncontiguous versus a strict view-only reshape: the strict form would reject valid programs after a transpose. Chosen copy-on-noncontiguous.
- `slice` with a step versus separate stride operation: a step keeps one primitive for indexing and striding. Chosen the step form.

## Referenced by

[[Elementwise]] · [[Reduce]] · [[Linalg]] · [[Join]]
