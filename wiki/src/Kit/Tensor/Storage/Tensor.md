---
type: module
path: "@root/src/Kit/Tensor/Storage/Tensor.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, storage, deep]
aliases: [Tensor, Kit.Tensor.Storage.Tensor]
---

# Tensor

> /** @Kit.Tensor.Storage.Tensor — the strided tensor value and its layout queries */

## Purpose

Defines the tensor value: a record of shared packed lanes plus shape, strides, offset, dtype, and device. Every other tensor module builds on this record. The module promises that a view shares lanes with its source, that writes are rounded onto the dtype at construction, and that layout queries (contiguity, density, element positions) are answered from metadata alone. No arithmetic lives here.

## Interface

### Signatures

```pudu
export type Tensor = { data: Lanes.Lanes, dtype: DType, shape: Array[Int], strides: Array[Int], offset: Int, device: Device }

export fn fromValues(elements: &Array[Float64], shape: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn wrap(data: Lanes.Lanes, shape: Array[Int], dtype: DType) -> Tensor
export fn wrapRounded(data: Lanes.Lanes, shape: Array[Int], dtype: DType) -> Tensor
export fn rounded(elements: &Array[Float64], dtype: DType) -> Array[Float64]
export fn rank(tensor: &Tensor) -> Int
export fn count(tensor: &Tensor) -> Int
export fn extent(tensor: &Tensor, axis: Int) -> Fallible[Int]
export fn byteSize(tensor: &Tensor) -> Int
export fn isContiguous(tensor: &Tensor) -> Bool
export fn isDense(tensor: &Tensor) -> Bool
export fn positions(tensor: &Tensor) -> Array[Int]
export fn positionsOf(shape: &Array[Int], strides: &Array[Int], offset: Int) -> Array[Int]
export fn lanes(tensor: &Tensor) -> Lanes.Lanes
export fn values(tensor: &Tensor) -> Array[Float64]
export fn contiguous(tensor: &Tensor) -> Tensor
export fn item(tensor: &Tensor) -> Fallible[Float64]
export fn at(tensor: &Tensor, index: &Array[Int]) -> Fallible[Float64]
export fn cast(tensor: &Tensor, dtype: DType) -> Tensor
export fn describe(tensor: &Tensor) -> Str
export fn physicalByteSize(tensor: &Tensor) -> Int
export fn storageOverheadRatio(tensor: &Tensor) -> Float64
export fn allFinite(tensor: &Tensor) -> Bool
export fn allBounded(tensor: &Tensor, limit: Float64) -> Bool
export type ComplexTensor = { real: Tensor, imag: Tensor }
export fn complexFromParts(real: Tensor, imag: Tensor) -> Fallible[ComplexTensor]
export fn complexMul(left: &ComplexTensor, right: &ComplexTensor) -> Fallible[ComplexTensor]
```

`wrap` trusts its caller: the lanes must already be rounded onto `dtype`. `wrapRounded` performs that rounding. `fromValues` is the only entry that accepts caller-supplied `Float64` values and rounds them.

### Governance

- The record fields are the complete tensor state. No other module stores data outside them.
- `wrap` and `wrapRounded` set `offset` to zero and `strides` to row-major for the given shape. A view with other strides is built only by the Layout tier.
- `device` is always `Devices.CPU` for tensors built here.
- Errors flow through `Fallible[_]` using the error kinds `ShapeMismatch`, `InvalidArgument`, `OutOfBounds`.

### Linkage

- **Requires:** `Std.Lanes` (packed storage), [[Device]], [[DType]], [[Error]], [[Rounding]] (rounding on write, bulk form of [[Precision]]), [[Shape]] (validation, row-major strides, rendering)
- **Consumed by:** [[View]], [[Create]], [[Elementwise]], [[Reduce]], [[Linalg]], [[Join]]

- `complexMul` refuses real and imaginary parts of differing shapes.

## Algorithm

1. **Construct from values.** `fromValues` validates the shape, checks that the element count matches, rounds every element onto the dtype, packs the result into lanes, and wraps it.
2. **Wrap prerounded lanes.** `wrap` stores the lanes as given with row-major strides and offset zero.
3. **Round on write.** `wrapRounded` returns `wrap` directly for float64, otherwise rounds all lanes at once through `Rounding.roundLanes` and wraps the result. `rounded` packs its elements into lanes, applies the same bulk rounding, and unpacks the result.
4. **Layout queries.** `isContiguous` compares strides with row-major strides of the shape. `isDense` additionally requires offset zero and that the storage holds exactly `count` lanes.
5. **Positions.** `positionsOf` returns the identity range when the view is row-major. Otherwise it walks an odometer over the outer axes and steps the innermost axis by its stride, emitting one storage index per element.
6. **Materialize lanes.** `lanes` returns the storage itself when dense, a storage window when contiguous, and a gather over `positions` otherwise.
7. **Copy to dense.** `contiguous` returns the tensor unchanged when dense, otherwise wraps a fresh copy of `lanes`.
8. **Element access.** `at` normalizes negative coordinates, bounds-checks each axis, and reads storage at offset plus the dot product of coordinates and strides.
9. **Cast.** `cast` returns the tensor when the dtype is unchanged, otherwise rounds its lanes onto the new dtype.

## Negative Logic (Prohibited Paths)

- Do NOT pass unrounded `Float64` lanes to `wrap`. Use `wrapRounded` or `fromValues`.
- Do NOT mutate `data` in place. Lanes are shared between views; a write through one view is visible through all.
- Do NOT store a dtype other than the one lanes were rounded to.
- Do NOT derive `device` from input tensors. Construction here always targets the CPU device.
- Do NOT call `positions` on large non-dense views in inner loops; use `lanes` or a kernel that walks lanes directly.

## Edge Cases

- Rank-zero tensor: `count` is the shape product (one element), `positionsOf` returns `[offset]`, `at` with an empty index reads the offset.
- Zero-extent axis: `positionsOf` returns an empty array; `count` is zero; `isDense` is true only when offset is zero and storage is empty.
- `lanes` on a non-dense view returns the gathered lanes. A gather cannot fail: views are built only by the Layout tier from in-bounds parent strides, and kernels wrap exactly `count` lanes. The empty result on a failed gather is a defensive floor, not a reported state.
- `item` requires exactly one element; `at` accepts negative coordinates, counted from the end of the axis.
- A view sharing a larger storage is not dense even when contiguous, because `Lanes.count` differs from `count`.
- `extent` accepts negative axes via `Shape.normalizeAxis`.

## Depth

DEPTH status DEEP. The record exposes six fields and about twenty operations. Callers never touch lane offsets directly; the layout invariant (lanes shared, metadata per view, rounding on write) is concentrated here. Deletion test: removing the module scatters rounding, row-major stride construction, and position walking across every kernel.

## Grill Log

- **Q:** Should a view store its own copy of the data, or share lanes with its source?
  **A:** Share. Views hold a reference to the same lanes plus their own metadata, so slicing, transposing, and broadcasting move no element. _Rationale:_ view operations are metadata-only by contract, and the layout queries depend on that. _Rejected:_ copy-on-view (turns every slice into a full copy and makes view semantics depend on size). **Status:** RESOLVED

- **Q:** Where is dtype rounding applied?
  **A:** On write, at the moment a tensor is built from values or from kernel output. Rounding goes through the precision module. _Rationale:_ every stored element belongs to the dtype's value set, so later reads need no conversion. _Rejected:_ rounding on read (repeats work per read and lets unrounded values flow into kernels). **Status:** RESOLVED

- **Q:** Should `lanes` return a `Result` when a gather cannot be built?
  **A:** No. Views are built only by the Layout tier from in-bounds parent strides, and kernels wrap exactly `count` lanes, so a failed gather is unreachable. The empty result is a defensive floor, not a reported state. _Rationale:_ an error path no input can reach would add error plumbing to every kernel without catching a real fault. _Rejected:_ returning `Result` from every read (forces error plumbing through every kernel for an unreachable case). **Status:** RESOLVED

- **Q:** Should `wrap` check rounding itself?
  **A:** No. Kernels call `wrap` on lanes they have just rounded, so the check would duplicate work on the hot path. The contract is documented on the signature instead. _Rationale:_ rounding is paid once, at the kernel boundary. _Rejected:_ checking every lane in `wrap` (doubles the cost of every operation). **Status:** RESOLVED

## Variants

- `wrap` versus `wrapRounded`: the first trusts its caller, the second pays for rounding. Chosen per call site by whether the producing kernel already rounded.
- `fromValues` versus `wrap` after manual rounding: `fromValues` validates the element count against the shape; `wrap` does not. Rejected a single entry point because validation is needed only for untrusted input.

## Referenced by

[[View]] · [[Create]] · [[Elementwise]] · [[Reduce]] · [[Linalg]] · [[Join]] · [[src/Kit/Classical/_MOC]]
