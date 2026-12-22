---
type: module
path: "@root/src/Kit/Tensor/Construct/Create.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, construct]
aliases: [Create, Kit.Tensor.Construct.Create]
---

# Create

> /** @Kit.Tensor.Construct.Create — tensors built from a fill rule */

## Purpose

Builds fresh tensors from a fill rule: a constant, a numeric range, an identity matrix, or seeded random draws. The module promises that every produced element already belongs to the requested dtype and that random construction threads the random stream explicitly, returning the advanced stream to the caller.

## Interface

### Signatures

```pudu
export fn full(shape: &Array[Int], value: Float64, dtype: DType) -> Fallible[Tensor]
export fn zeros(shape: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn ones(shape: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn scalar(value: Float64, dtype: DType) -> Tensor
export fn arange(start: Float64, stop: Float64, step: Float64, dtype: DType) -> Fallible[Tensor]
export fn eye(n: Int, dtype: DType) -> Fallible[Tensor]
export fn uniform(stream: &Stream, shape: &Array[Int], low: Float64, high: Float64, dtype: DType) -> Drawn[Tensor]
export fn normal(stream: &Stream, shape: &Array[Int], mean: Float64, deviation: Float64, dtype: DType) -> Drawn[Tensor]
export fn fullLike(like: &Tensor, value: Float64) -> Fallible[Tensor]
```

### Governance

- Constant values are rounded onto the dtype before being stored (`Precision.round`).
- Random construction takes a `Stream` and returns the next stream. No hidden global generator exists.
- Shape validation (`Shape.validate`) runs before any allocation.
- Allocation failure surfaces as `ResourceExhausted`.

### Linkage

- **Requires:** `Std.Lanes` (filled, ramp, packed storage), `Std.Math.Float` (ceiling, integer conversion), [[DType]], [[Error]], [[Precision]] (constant rounding), [[Shape]] (validation), [[Stream]] (seeded draws), [[Tensor]] (record construction)
- **Consumed by:** higher tensor and model tiers (not imported by [[View]], [[Elementwise]], [[Reduce]], [[Linalg]], or [[Join]])

## Algorithm

1. **Full.** Validate the shape to get the element count, round the value onto the dtype once, fill a lane run of that length, and wrap it. Allocation failure returns `ResourceExhausted`.
2. **Zeros and ones.** Delegate to `full` with zero or one.
3. **Scalar.** Wrap a one-lane run holding the rounded value under the empty shape.
4. **Arange.** Reject a zero step, and reject a non-finite start, stop, or step, each with `InvalidArgument`. Compute the ceiling of the span over the step, convert to an integer, and clamp negatives to zero. Validate the shape `[length]`, build a ramp, and round it onto the dtype.
5. **Eye.** Validate `[n, n]`, then emit one for each diagonal cell and zero elsewhere, row by row, and wrap.
6. **Uniform.** Validate the shape. Draw `total` values from the stream with the uniform-between source, and return the advanced stream with the rounded tensor.
7. **Normal.** Validate the shape, draw `total` standard normal values, scale by the deviation, shift by the mean, round, and return the advanced stream.
8. **Full like.** Reuse the shape and dtype of an existing tensor.

## Negative Logic (Prohibited Paths)

- Do NOT store an unrounded constant. Constants pass through `Precision.round` first.
- Do NOT use an ambient random generator. Random construction must take and return a stream.
- Do NOT allocate before `Shape.validate` has accepted the shape.
- Do NOT import the view or operation tiers from this module; construction sits below them.
- Do NOT treat a zero `arange` step as a request for the empty range. It is an error.
- Do NOT pass an infinite or undefined bound or step to `arange`. The length of such a range has no finite value, so it is refused.

## Edge Cases

- `arange` with a span that is negative or does not convert to an integer yields length zero.
- `arange` with an infinite or undefined start, stop, or step is refused with `InvalidArgument`.
- `eye` with `n` of zero yields the empty shape `[0, 0]`.
- `uniform` with `low` equal to `high` produces a constant draw path (the stream still advances).
- `scalar` returns a tensor of rank zero with count one.

## Depth

DEPTH status MODERATE. Nine constructors over three primitives (lane fill, lane ramp, stream draws). Each is shallow, but they centralize the rule that construction rounds and threads randomness explicitly. Deletion test: removing the module moves fill and stream threading into every caller.

## Grill Log

- **Q:** Should random construction use a global generator?
  **A:** No. It takes a `Stream` and returns the advanced stream with the tensor. _Rationale:_ seeded determinism must survive composition, and an ambient generator makes results depend on call order elsewhere. _Rejected:_ a module-level generator (hidden state breaks reproducibility). **Status:** RESOLVED

- **Q:** Should `full` round its value or leave rounding to the dtype reader?
  **A:** Round once at construction, then fill. _Rationale:_ every stored element belongs to the dtype's value set (see [[Tensor]]). _Rejected:_ rounding on read (see the Storage decision). **Status:** RESOLVED

- **Q:** What should `arange` do with a zero step?
  **A:** Reject with `InvalidArgument`. _Rationale:_ a zero step has no well-defined length, and an empty result would hide the caller's bug. _Rejected:_ returning an empty range (silent). **Status:** RESOLVED

- **Q:** Should `arange` take its length from the span or from an explicit count?
  **A:** From the ceiling of the span over the step, matching the half-open range convention. _Rationale:_ one length rule for all callers. _Rejected:_ an explicit count parameter (a second source of truth). **Status:** RESOLVED

- **Q:** Should `arange` accept an infinite or undefined bound or step?
  **A:** No. A range with an infinite bound has no finite length, and an undefined bound has no range. _Rationale:_ a length of zero would hide the caller's bug, and any other length would be a guess. _Rejected:_ a length of zero for a non-finite span. **Status:** RESOLVED

## Variants

- `normal` as a transform of `uniform` draws versus a dedicated normal source: the current form reuses the normal source inside `Streams.many` and scales afterward. Chosen to keep the scale and shift in lane kernels.
- `eye` built from cell pushes versus a diagonal ramp: the cell form is simpler to read; the diagonal form was not adopted because `eye` is not on a measured hot path.

## Referenced by

Higher tensor and model tiers. Within this unit, [[Tensor]] is the only import.

- [[test/Kit/ShapeReferenceTest]]
