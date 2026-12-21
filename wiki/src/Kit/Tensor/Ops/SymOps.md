---
type: module
path: "@root/src/Kit/Tensor/Ops/SymOps.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, symbolic, storage, complex]
aliases: [SymOps, Symbolic Shape Ops and Storage Introspection]
---

# SymOps

> `@Kit.Tensor.Ops.SymOps`: Portable symbolic scalar and shape operations, complex dtype casts, and backing storage introspection.

## Purpose

Exposes portable value-semantic symbolic integer/float shape helpers (`symInt`, `symFloat`, `symIte`, `symMax`, `symMin`, `symNot`, `symSqrt`, `symSum`, `symConstrainRange`, `symConstrainRangeForSize`, `symFreshSize`), complex dtype cast shorthands (`cdouble`, `cfloat`, `chalf`), and dense tensor storage introspection (`UntypedStorage`, `qscheme`, `storage`, `storageType`, `untypedStorage`, `isSetTo`, `recordStream`, `typename`).

## Interface

### Signatures

```pudu
export type UntypedStorage = { nbytes: Int, elementCount: Int, device: Device } derives Show, Ord, Encode, Decode

export fn symInt(value: Float64) -> Result[Int, KitError]
export fn symFloat(value: Int) -> Float64
export fn symIte(cond: Bool, whenTrue: Int, whenFalse: Int) -> Int
export fn symMax(a: Int, b: Int) -> Int
export fn symMin(a: Int, b: Int) -> Int
export fn symNot(cond: Bool) -> Bool
export fn symSqrt(value: Float64) -> Result[Float64, KitError]
export fn symSum(values: &Array[Int]) -> Int
export fn symConstrainRange(value: Int, minVal: Option[Int], maxVal: Option[Int]) -> Result[Int, KitError]
export fn symConstrainRangeForSize(size: Int, minVal: Option[Int], maxVal: Option[Int]) -> Result[Int, KitError]
export fn symFreshSize(counter: Int) -> Result[(Int, Int), KitError]

export fn cdouble(x: &Tensor) -> Tensor
export fn cfloat(x: &Tensor) -> Tensor
export fn chalf(x: &Tensor) -> Tensor
export fn qscheme(x: &Tensor) -> Str
export fn storage(x: &Tensor) -> Array[Float64]
export fn storageType(x: &Tensor) -> Str
export fn untypedStorage(x: &Tensor) -> UntypedStorage
export fn isSetTo(a: &Tensor, b: &Tensor) -> Bool
export fn recordStream(x: &Tensor, streamId: Int) -> Result[Tensor, KitError]
export fn typename(x: &Tensor) -> Str
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, and `Kit.Tensor.Storage.*`.
- Symbolic integer and square-root helpers refuse non-finite, negative, or out-of-range inputs with `InvalidArgument` rather than supplying silent defaults.
- `symConstrainRange` and `symConstrainRangeForSize` validate both bound ordering (`minVal <= maxVal`) and value membership.
- `symFreshSize` threads an explicit non-negative counter and returns `(nextCounter, allocatedId)` with no global mutable state.
- `recordStream` validates a non-negative `streamId` and returns the tensor unchanged on synchronous host lanes.

### Linkage

- **Requires:** `Std.Json`, `Std.Lanes`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Platform.Device`, `Kit.Core.Types.DType`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `symInt` must refuse `NaN`, infinite, or out-of-range `Float64` values instead of silently returning `0`.
- `symSqrt` must refuse `NaN` or negative inputs instead of returning `0.0`.
- `symConstrainRange` must refuse inverted bounds (`minVal > maxVal`) or values outside `[minVal, maxVal]`.
- `symConstrainRangeForSize` must refuse negative sizes or negative bounds.
- `symFreshSize` and `recordStream` must refuse negative counter or stream identifiers.

## Depth

DEPTH DEEP. Complete portable symbolic scalar/shape utilities, complex casts, and value-semantic storage introspection without mutable global state.

## Grill Log

- **Q:** Which complex dtype should `chalf` target when `Kit.Core.Types.DType` defines `Complex64` and `Complex128` without a 32-bit complex variant?
  **A:** Cast to `Dtypes.Complex64`, the narrowest complex dtype supported by `Kit.Core.Types.DType`. _Rationale:_ preserves complex family semantics without introducing an unbacked `DType` variant across all precision tables. _Rejected:_ failing unconditionally or silently casting to `Float16`. **RESOLVED**
- **Q:** How should `symFreshSize` allocate fresh symbolic size identifiers without global mutable counters?
  **A:** Accept an explicit non-negative `counter: Int` and return `Ok((counter + 1, counter))`. _Rationale:_ pure value-semantic reproducibility consistent with `Kit.Random.Sources.Stream` and `Kit.Autograd.Graph.Tape`. _Rejected:_ hidden mutable process state. **RESOLVED**
- **Q:** How should `isSetTo` determine storage equivalence for value-semantic `Tensor` views?
  **A:** Compare dtype, shape, strides, offset, device, and backing lane arrays for exact equality. _Rationale:_ `Tensor` values carry immutable packed `Lanes` rather than raw pointer identities. _Rejected:_ comparing only shape and dtype while ignoring offset, strides, or data. **RESOLVED**
- **Q:** What should `qscheme` return for dense `Tensor` values?
  **A:** Return `"none"` because dense `Tensor` values are unquantized (quantized values live in `Kit.Quantization`). _Rationale:_ matches `TensorMeta.isQuantized` returning `false`. _Rejected:_ fabricating a quantization scheme name. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
