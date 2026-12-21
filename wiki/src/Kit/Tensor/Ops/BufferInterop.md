---
type: module
path: "@root/src/Kit/Tensor/Ops/BufferInterop.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, interop, buffer, dlpack]
aliases: [BufferInterop, Tensor Buffer Interoperability]
---

# BufferInterop

> `@Kit.Tensor.Ops.BufferInterop`: Portable strided buffer exchange, nominal tensor tagging, shape-checked parameter loading, and deterministic storage address digests.

## Purpose

Provides the value-semantic buffer interoperability surface for `Kit.Tensor`: validated construction from portable strided buffer descriptors (`DlpackCapsule`, `fromDlpack`), nominal tensor tagging (`TaggedTensor`, `asSubclass`), shape-validated dtype-aligned parameter loading (`moduleLoad`), and deterministic 64-bit storage address digests (`dataPtr`, `constDataPtr`).

## Interface

### Signatures

```pudu
export type DlpackCapsule = { values: Array[Float64], shape: Array[Int], strides: Array[Int], dtype: DType, byteOffset: Int } derives Show, Ord, Encode, Decode
export type TaggedTensor = { tag: Str, tensor: Tensor }

export fn fromDlpack(capsule: &DlpackCapsule) -> Result[Tensor, KitError]
export fn asSubclass(tensor: &Tensor, tag: Str) -> Result[TaggedTensor, KitError]
export fn moduleLoad(destination: &Tensor, source: &Tensor) -> Result[Tensor, KitError]
export fn dataPtr(tensor: &Tensor) -> UInt64
export fn constDataPtr(tensor: &Tensor) -> UInt64
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, and `Kit.Tensor.Storage.*`.
- `fromDlpack` validates shape extents via `Shape.validate`, rank parity between `shape` and `strides`, non-negative strides, non-negative element-aligned `byteOffset`, and backing buffer bounds before rounding values onto `capsule.dtype`.
- `asSubclass` refuses empty tags and malformed tensor metadata (`shape.length() != strides.length()`).
- `moduleLoad` refuses mismatched shapes and casts `source` onto `destination.dtype` via `Tensors.cast`.
- `dataPtr` and `constDataPtr` compute a deterministic FNV-1a 64-bit digest over storage offset, lane count, element byte width, and IEEE-754 lane bit patterns.

### Linkage

- **Requires:** `Std.Json`, `Std.Lanes`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Platform.Device`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `fromDlpack` must refuse negative extents, rank mismatches between `shape` and `strides`, negative strides, negative or unaligned `byteOffset`, and any strided view whose maximum addressable index reaches or exceeds `values.length()`.
- `asSubclass` must refuse an empty `tag` string or a tensor whose `shape` and `strides` lengths differ.
- `moduleLoad` must refuse `source` and `destination` tensors with differing shapes instead of broadcasting or truncating.

## Depth

DEPTH DEEP. Complete strided descriptor validation, nominal tensor tagging, shape-checked dtype loading, and deterministic storage digest queries.

## Grill Log

- **Q:** How should `fromDlpack` interpret `byteOffset` when backing storage is stored as `Array[Float64]` lanes?
  **A:** Require `byteOffset >= 0` and `byteOffset % Dtypes.bytes(capsule.dtype) == 0`, then convert to an element offset `byteOffset / Dtypes.bytes(capsule.dtype)` checked against `capsule.values.length()` and the maximum strided index. _Rationale:_ preserves portable byte-offset alignment invariants while mapping cleanly onto logical element indexing in `Lanes`. _Rejected:_ silently dividing with truncation or ignoring `byteOffset`. **RESOLVED**
- **Q:** Should `fromDlpack` round incoming `values` onto `capsule.dtype`?
  **A:** Yes, apply `Tensors.rounded(&capsule.values, capsule.dtype)` before constructing `Lanes`. _Rationale:_ upholds the `Kit.Tensor.Storage.Tensor` invariant that every stored lane conforms to the tensor's declared dtype. _Rejected:_ storing unrounded `Float64` values under a narrower dtype label. **RESOLVED**
- **Q:** How should `dataPtr` and `constDataPtr` provide stable pointer-like identities without exposing raw host memory addresses?
  **A:** Compute a deterministic 64-bit FNV-1a digest over `tensor.offset`, backing lane count, `Dtypes.bytes(tensor.dtype)`, and each lane's `F.toBits` representation. _Rationale:_ reproducible across runs and platforms, reflects both storage contents and view offset, and requires no unsafe raw pointers. _Rejected:_ returning a constant `0u64` or an unstable runtime address. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
