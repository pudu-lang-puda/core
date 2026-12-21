---
type: module
path: "@root/src/Kit/Tensor/Ops/CastsAndMeta.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, casts, metadata]
aliases: [CastsAndMeta, Dtype Casts and Metadata]
---

# CastsAndMeta

> `@Kit.Tensor.Ops.CastsAndMeta`: Shorthand dtype casts, tensor metadata predicates, casting rules, seeded random helpers, and strided/indexed scatter and diagonal embedding operations.

## Purpose

Provides concise dtype conversion shorthands (`half`, `float32`, `double`, `int32`, `long`, `short`, `byte`, `char`, `to`), tensor metadata and dtype predicates (`itemsize`, `nelement`, `ndimension`, `isSigned`, `isComplex`, `isReal`, `canCast`, `resultType`, `shapeOf`, `strideOf`), and core tensor helpers (`scalarTensor`, `emptyLike`, `positive`, `negative`, `sgn`, `rand`, `randn`, `randintLike`, `takeAlongDim`, `selectScatter`, `sliceScatter`, `diagEmbed`, `asStrided`).

## Interface

### Signatures

```pudu
export fn half(x: &Tensor) -> Tensor
export fn float32(x: &Tensor) -> Tensor
export fn double(x: &Tensor) -> Tensor
export fn int32(x: &Tensor) -> Tensor
export fn long(x: &Tensor) -> Tensor
export fn short(x: &Tensor) -> Tensor
export fn byte(x: &Tensor) -> Tensor
export fn char(x: &Tensor) -> Tensor
export fn to(x: &Tensor, dtype: DType) -> Tensor

export fn itemsize(x: &Tensor) -> Int
export fn nelement(x: &Tensor) -> Int
export fn ndimension(x: &Tensor) -> Int
export fn isSigned(x: &Tensor) -> Bool
export fn isComplex(x: &Tensor) -> Bool
export fn isReal(x: &Tensor) -> Bool
export fn canCast(fromDtype: DType, toDtype: DType) -> Bool
export fn resultType(a: &Tensor, b: &Tensor) -> DType
export fn shapeOf(x: &Tensor) -> Array[Int]
export fn strideOf(x: &Tensor) -> Array[Int]

export fn scalarTensor(value: Float64, dtype: DType) -> Tensor
export fn emptyLike(like: &Tensor) -> Result[Tensor, KitError]
export fn positive(x: &Tensor) -> Tensor
export fn negative(x: &Tensor) -> Result[Tensor, KitError]
export fn sgn(x: &Tensor) -> Result[Tensor, KitError]
export fn rand(stream: &Stream, shape: &Array[Int], dtype: DType) -> Result[(Stream, Tensor), KitError]
export fn randn(stream: &Stream, shape: &Array[Int], dtype: DType) -> Result[(Stream, Tensor), KitError]
export fn randintLike(stream: &Stream, like: &Tensor, low: Int, high: Int) -> Result[(Stream, Tensor), KitError]
export fn takeAlongDim(x: &Tensor, indices: &Tensor, dim: Int) -> Result[Tensor, KitError]
export fn selectScatter(x: &Tensor, src: &Tensor, dim: Int, index: Int) -> Result[Tensor, KitError]
export fn sliceScatter(x: &Tensor, src: &Tensor, dim: Int, start: Int, end: Int, step: Int) -> Result[Tensor, KitError]
export fn diagEmbed(x: &Tensor, offset: Int) -> Result[Tensor, KitError]
export fn asStrided(x: &Tensor, size: &Array[Int], stride: &Array[Int], storageOffset: Int) -> Result[Tensor, KitError]
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, `Kit.Random.*`, `Kit.Tensor.Storage.*`, `Kit.Tensor.Construct.*`, and `Kit.Tensor.Ops.*`.
- `canCast` dispatches through a `const` family-tier table (`Logical < Unsigned/Signed < Floating < Complex`).
- `asStrided` validates `size`, `stride` length, non-negative `storageOffset`, and full min/max storage bounds before creating a view.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Std.Option`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Random.Sources.Stream`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Ops.Elementwise`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `asStrided` must refuse any view whose minimum or maximum accessed lane index lies outside `[0, Lanes.count(x.data))`.
- `randintLike` must refuse `low >= high` rather than clamping or swapping endpoints.
- `selectScatter` and `sliceScatter` must reject mismatched `src` shapes with `ShapeMismatch`.

## Depth

DEPTH DEEP. Safe bounds-checked strided views, N-dimensional scatter/gather, and constant-table dtype casting predicates.

## Grill Log

- **Q:** Should `emptyLike` leave uninitialized memory or return a deterministic zero-filled tensor?
  **A:** Return a deterministic zero-filled tensor via `Create.zeros(&like.shape, like.dtype)`. _Rationale:_ Pudu `Lanes` are always initialized and deterministic across platforms. _Rejected:_ exposing uninitialized buffer state. **RESOLVED**
- **Q:** How should `canCast` determine safe kind-preserving casts without an if-ladder?
  **A:** Lookup each dtype's `Family` in a module-level `const FAMILY_TIER` map (`Logical: 0, Unsigned: 1, Signed: 1, Floating: 2, Complex: 3`) and compare `fromTier <= toTier`. _Rationale:_ satisfies the `const` table rule and matches kind-widening semantics. _Rejected:_ branching per `DType` variant. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]]
