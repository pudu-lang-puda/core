---
type: module
path: "@root/src/Kit/Tensor/Ops/CopyViews.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, views, copy, buffer]
aliases: [CopyViews, Tensor CopyViews]
---

# CopyViews

> `@Kit.Tensor.Ops.CopyViews`: Contiguous materializing copy-view operations and functional tensor copy, fill, random, map, resize, storage-set, embedding renormalization, and raw buffer/file decoders.

## Purpose

Provides contiguous-copying variants of every strided layout view (`aliasCopy`, `asStridedCopy`, `detachCopy`, `diagonalCopy`, `expandCopy`, `narrowCopy`, `permuteCopy`, `selectCopy`, `sliceCopy`, `splitCopy`, `splitWithSizesCopy`, `squeezeCopy`, `tCopy`, `transposeCopy`, `unbindCopy`, `unfoldCopy`, `unsqueezeCopy`, `viewAsComplexCopy`, `viewAsRealCopy`, `viewCopy`) alongside functional mutation and construction operations (`copy`, `zero`, `random`, `map`, `resize`, `resizeAs`, `set`, `shareMemory`, `embeddingRenorm`, `fromBuffer`, `fromFile`).

## Interface

### Signatures

```pudu
export fn aliasCopy(tensor: &Tensor) -> Tensor
export fn asStridedCopy(tensor: &Tensor, size: &Array[Int], stride: &Array[Int], storageOffset: Int) -> Fallible[Tensor]
export fn detachCopy(tensor: &Tensor) -> Tensor
export fn diagonalCopy(tensor: &Tensor, offset: Int, dim1: Int, dim2: Int) -> Fallible[Tensor]
export fn expandCopy(tensor: &Tensor, target: &Array[Int]) -> Fallible[Tensor]
export fn narrowCopy(tensor: &Tensor, dim: Int, start: Int, length: Int) -> Fallible[Tensor]
export fn permuteCopy(tensor: &Tensor, order: &Array[Int]) -> Fallible[Tensor]
export fn selectCopy(tensor: &Tensor, axis: Int, index: Int) -> Fallible[Tensor]
export fn sliceCopy(tensor: &Tensor, axis: Int, start: Int, stop: Int, step: Int) -> Fallible[Tensor]
export fn splitCopy(tensor: &Tensor, splitSize: Int, dim: Int) -> Fallible[Array[Tensor]]
export fn splitWithSizesCopy(tensor: &Tensor, sizes: &Array[Int], dim: Int) -> Fallible[Array[Tensor]]
export fn squeezeCopy(tensor: &Tensor) -> Tensor
export fn tCopy(tensor: &Tensor) -> Fallible[Tensor]
export fn transposeCopy(tensor: &Tensor, first: Int, second: Int) -> Fallible[Tensor]
export fn unbindCopy(tensor: &Tensor, dim: Int) -> Fallible[Array[Tensor]]
export fn unfoldCopy(tensor: &Tensor, dim: Int, size: Int, step: Int) -> Fallible[Tensor]
export fn unsqueezeCopy(tensor: &Tensor, axis: Int) -> Fallible[Tensor]
export fn viewAsComplexCopy(tensor: &Tensor) -> Fallible[ComplexPair]
export fn viewAsRealCopy(pair: &ComplexPair) -> Fallible[Tensor]
export fn viewCopy(tensor: &Tensor, shape: &Array[Int]) -> Fallible[Tensor]
export fn copy(target: &Tensor, src: &Tensor) -> Fallible[Tensor]
export fn zero(tensor: &Tensor) -> Fallible[Tensor]
export fn random(stream: &Stream, tensor: &Tensor, low: Int, high: Int) -> Drawn[Tensor]
export fn map(tensor: &Tensor, other: &Tensor, f: BiMapper[Float64, Float64, Float64]) -> Fallible[Tensor]
export fn resize(tensor: &Tensor, shape: &Array[Int]) -> Fallible[Tensor]
export fn resizeAs(tensor: &Tensor, template: &Tensor) -> Fallible[Tensor]
export fn set(target: &Tensor, source: &Tensor) -> Fallible[Tensor]
export fn shareMemory(tensor: &Tensor) -> Tensor
export fn embeddingRenorm(weights: &Tensor, indices: &Array[Int], maxNorm: Float64, normType: Float64) -> Fallible[Tensor]
export fn fromBuffer(buffer: &Bytes, dtype: DType, count: Int, offset: Int) -> Fallible[Tensor]
export fn fromFile(path: Str, dtype: DType, size: Int) -> Fallible[Tensor]
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, `Kit.Random.*`, `Kit.Tensor.Storage.*`, `Kit.Tensor.Layout.*`, `Kit.Tensor.Construct.*`, and `Kit.Tensor.Ops.*`.
- Every `*Copy` function always allocates fresh dense row-major storage (`offset == 0`, row-major strides) so callers receive an independent buffer even when the input view is already dense.
- `map` uses `BiMapper[Float64, Float64, Float64]` from `Kit.Core.Functions.Callback` rather than an inline function type.
- `fromBuffer` and `fromFile` delegate decoding to `Kit.Tensor.Storage.Physical.unpack`, enforcing exact byte bounds and dtype alignment.
- Files are read through `Kit.Core.Platform.Files.readWhole`, whose peak stays near the size of the file.

- Row norms read `Elementary.power`, so an undefined element gives an undefined norm.

### Linkage

- **Requires:** `Std.Bytes`, `Std.Io`, `Std.Lanes`, `Std.Math.Float`, `Std.Option`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Random.Sources.Stream`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Layout.Transform`, `Kit.Tensor.Layout.View`, `Kit.Tensor.Ops.CastsAndMeta`, `Kit.Tensor.Ops.FinalCompat`, `Kit.Tensor.Ops.Signal`, `Kit.Tensor.Storage.Physical`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Do not import from `Kit.Tensor.Compose.*` or `Kit.Tensor.Sparse.*` (tier violation).
- Do not silently share backing lanes from a `*Copy` function when the input is already dense; always materialize fresh storage.
- Do not accept `splitSize <= 0`, `unfoldCopy` `step <= 0` or `size > extent`, `random` `low >= high`, `embeddingRenorm` non-positive `maxNorm` or `normType`, or out-of-bounds buffer offsets/counts.

## Depth

DEPTH DEEP. Full contiguous copy-view and functional tensor mutation/buffer decoding surface within `Ops` tier bounds.

## Grill Log

- **Q:** Should `*Copy` operations return `*tensor` when the view is already dense, or always allocate a fresh `Lanes` buffer?
  **A:** Always materialize a fresh `Lanes` buffer via `Lanes.fromArray(&Tensors.values(&view))`. _Rationale:_ copy-view semantics explicitly guarantee independent contiguous storage rather than aliasing the source lanes. _Rejected:_ delegating to `Tensors.contiguous`, which returns an alias when `isDense` is true. **RESOLVED**
- **Q:** How should `splitCopy` and `splitWithSizesCopy` be implemented given that `Kit.Tensor.Compose.Join.split` lives in a higher tier?
  **A:** Implement both directly over `View.slice` and `materialize` inside `Ops`. _Rationale:_ respects the `units.toml` tier ordering (`Ops` below `Compose`) without duplicating complex logic. _Rejected:_ moving `CopyViews` to `Compose` or violating tier boundaries. **RESOLVED**
- **Q:** How should `fromBuffer` interpret `count == -1` and misaligned trailing bytes?
  **A:** `count == -1` decodes all remaining elements from `offset` to the end of `buffer`, failing with `InvalidArgument` if `(length - offset)` is not a multiple of `Dtypes.bytes(dtype)`. _Rationale:_ prevents silent truncation of partial elements while supporting full-buffer decoding. _Rejected:_ silently ignoring trailing bytes. **RESOLVED**
- **Q:** How should `resize` behave when the new element count differs from the source?
  **A:** Preserve existing flat elements in row-major order, truncating when shrinking and zero-padding when growing. _Rationale:_ deterministic, memory-safe functional semantics with no uninitialized memory exposure. _Rejected:_ refusing size changes or leaving undefined values. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
