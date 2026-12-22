---
type: module
path: "@root/src/Kit/Tensor/Ops/TensorMeta.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, metadata, rng, sobol]
aliases: [TensorMeta, Tensor Metadata and Deterministic RNG]
---

# TensorMeta

> `@Kit.Tensor.Ops.TensorMeta`: Portable tensor construction shorthands, dtype casts, complex/conjugation queries, layout introspection, deterministic RNG state management, and Sobol quasi-random sequence generation.

## Purpose

Exposes the portable tensor metadata and construction surface: array-to-tensor constructors (`asTensor`, `asarray`, `emptyPermuted`, `emptyStrided`, `newEmpty`), dtype casts (`bfloat16`, `toBool`, `toFloat`, `toInt`), complex construction and eager materialization helpers (`complex`, `conjPhysical`, `resolveConj`, `resolveNeg`, `isConj`, `isNeg`), layout and runtime predicates (`isTensor`, `isStorage`, `isLeaf`, `isMeta`, `isPinned`, `isQuantized`, `isShared`, `isInference`, `getDevice`, `dimOrder`, `shape`, `size`, `stride`, `storageOffset`, `view`, `pinMemory`, `indices`), deterministic RNG wrappers (`Generator`, `Event`, `manualSeed`, `initialSeed`, `seed`, `getRngState`, `setRngState`), and Gray-code Sobol quasi-random sequences (`SobolEngine`, `sobolEngine`, `sobolDraw`).

## Interface

### Signatures

```pudu
export type Generator = { stream: Stream, seed: Int }
export type Event = { id: Int, recorded: Bool, elapsedMs: Float64 } derives Show, Ord, Encode, Decode
export type SobolEngine = { dimension: Int, drawn: Int, scramble: Bool, seed: Int } derives Show, Ord, Encode, Decode

export fn asTensor(values: &Array[Float64], dims: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn asarray(values: &Array[Float64], dims: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn emptyPermuted(dims: &Array[Int], physicalLayout: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn emptyStrided(dims: &Array[Int], strides: &Array[Int], dtype: DType) -> Fallible[Tensor]
export fn newEmpty(like: &Tensor, dims: &Array[Int]) -> Fallible[Tensor]
export fn bfloat16(x: &Tensor) -> Tensor
export fn toBool(x: &Tensor) -> Tensor
export fn toFloat(x: &Tensor) -> Tensor
export fn toInt(x: &Tensor) -> Tensor

export fn complex(real: &Tensor, imag: &Tensor) -> Fallible[ComplexPair]
export fn conjPhysical(pair: &ComplexPair) -> Fallible[ComplexPair]
export fn resolveConj(pair: &ComplexPair) -> Fallible[ComplexPair]
export fn resolveNeg(x: &Tensor) -> Tensor
export fn isConj(x: &Tensor) -> Bool
export fn isNeg(x: &Tensor) -> Bool

export fn isTensor(x: &Tensor) -> Bool
export fn isStorage(x: &Tensor) -> Bool
export fn isLeaf(x: &Tensor) -> Bool
export fn isMeta(x: &Tensor) -> Bool
export fn isPinned(x: &Tensor) -> Bool
export fn isQuantized(x: &Tensor) -> Bool
export fn isShared(x: &Tensor) -> Bool
export fn isInference(x: &Tensor) -> Bool
export fn getDevice(x: &Tensor) -> Int
export fn dimOrder(x: &Tensor) -> Array[Int]
export fn shape(x: &Tensor) -> Array[Int]
export fn size(x: &Tensor, dim: Int) -> Fallible[Int]
export fn stride(x: &Tensor, dim: Int) -> Fallible[Int]
export fn storageOffset(x: &Tensor) -> Int
export fn view(x: &Tensor, target: &Array[Int]) -> Fallible[Tensor]
export fn pinMemory(x: &Tensor) -> Tensor
export fn indices(x: &Tensor) -> Fallible[Tensor]

export fn manualSeed(seedValue: Int) -> Generator
export fn initialSeed(gen: &Generator) -> Int
export fn seed(gen: &Generator) -> (Generator, Int)
export fn getRngState(gen: &Generator) -> UInt64
export fn setRngState(gen: &Generator, state: UInt64) -> Generator
export fn sobolEngine(dimension: Int, scramble: Bool, seedValue: Int) -> Fallible[SobolEngine]
export fn sobolDraw(engine: &SobolEngine, n: Int) -> Fallible[(SobolEngine, Tensor)]
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, `Kit.Random.*`, `Kit.Tensor.Storage.*`, `Kit.Tensor.Layout.*`, `Kit.Tensor.Construct.*`, and `Kit.Tensor.Ops.*`.
- `emptyPermuted` validates that `physicalLayout` is an exact permutation of `0..size.length()` before computing permuted strides.
- `emptyStrided` rejects negative strides and allocates exact storage capacity covering the maximum addressable offset.
- `view` enforces contiguity before reshaping; callers wanting implicit copies use `View.reshape`.
- Sobol direction numbers come from `Kit.Random.Sources.LowDiscrepancy`, which holds the primitive-polynomial table up to dimension 16. This module builds the engine over that table.

### Linkage

- **Requires:** `Std.Json`, `Std.Lanes`, `Std.Math.Float`, `Std.Option`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Platform.Device`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Random.Sources.LowDiscrepancy`, `Kit.Random.Sources.Stream`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Layout.View`, `Kit.Tensor.Ops.Elementwise`, `Kit.Tensor.Ops.Signal`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- `emptyPermuted` must refuse duplicate or out-of-range axes in `physicalLayout`.
- `emptyStrided` must refuse mismatched `size`/`stride` ranks or negative strides.
- `view` must refuse non-contiguous tensors instead of silently copying storage.
- `sobolEngine` must refuse `dimension < 1` or `dimension > 16`, and `sobolDraw` must refuse negative `n`.

## Depth

DEPTH DEEP. Complete portable metadata predicates, validated strided/permuted constructors, eager complex helpers, deterministic `Generator` state round-tripping, and Sobol quasi-random sampling.

## Grill Log

- **Q:** What should `getDevice` return for CPU tensors versus accelerator devices?
  **A:** Return `-1` when `x.device.kind == Devices.Cpu`, and `x.device.ordinal` otherwise. _Rationale:_ distinguishes host memory from zero-indexed accelerator ordinals in a single integer query. _Rejected:_ returning `0` for both CPU and accelerator 0. **RESOLVED**
- **Q:** How should `isConj`, `isNeg`, `isMeta`, `isPinned`, `isQuantized`, and `isShared` behave for dense eager `Tensor` values?
  **A:** Return `false` because dense `Tensor` values in `Kit.Tensor.Storage.Tensor` are always materialized, eager, pageable, unquantized host/device lanes without lazy negation/conjugation flags or inter-process shared memory. _Rationale:_ truthfully reflects runtime representation without fabricating hidden flags. _Rejected:_ adding unused flag fields to `Tensor`. **RESOLVED**
- **Q:** How should `SobolEngine` generate points deterministically without mutable global state?
  **A:** Store `(dimension, drawn, scramble, seed)` in the `SobolEngine` value and return `(updatedEngine, tensor)` from `sobolDraw`, computing 30-bit direction numbers from the table in `Kit.Random.Sources.LowDiscrepancy` with optional per-dimension XOR digital shift when `scramble` is `true`. _Rationale:_ pure value-semantic reproducibility matching `Kit.Random.Sources.Stream`. _Rejected:_ mutating global Sobol state. **RESOLVED**

- **Q**: Where does the Sobol direction table live?
  **A**: In `Kit.Random.Sources.LowDiscrepancy`, which exports `directions(dimension)` for dimensions `0..15` and `coordinate`. This module reads that table and builds the engine. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
