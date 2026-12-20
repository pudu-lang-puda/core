---
type: module
path: "@root/src/Kit/Metal/Shaders/Library.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, shaders, msl]
aliases: [MetalShaders, MSL]
---

# Library

> `@Kit.Metal.Shaders.Library`: Metal Shading Language (MSL) compute kernel catalog and threadgroup dispatch geometry.

## Purpose

Holds the closed `KernelKind` enum and const factory table of MSL compute kernel specifications (elementwise, tiled GEMM, row softmax, RMSNorm, RoPE) alongside Apple Silicon 32-lane SIMD-group dispatch grid calculation.

## Interface

### Signatures

```pudu
export type KernelKind = | Elementwise | TiledGemm | RowSoftmax | RmsNorm | RotaryEmbed derives Show, Ord, Encode, Decode
export type KernelSpec = { entry: Str, threadgroupWidth: Int, source: Str } derives Show, Ord, Encode, Decode
export type Grid = { threadgroups: Int, threadsPerGroup: Int } derives Show, Ord, Encode, Decode

export fn spec(kind: KernelKind) -> KernelSpec
export fn dispatchGrid(elements: Int, kind: KernelKind) -> Grid
```

### Linkage

- **Requires:** `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`.
- **Consumed by:** `Kit.Metal.Backend.Metal`, `test/Kit/ComputeTest`.

## Algorithm

Dispatches `KernelKind` through `SPECS` const table and computes ceiling threadgroup count aligned to `threadgroupWidth`.

## Negative Logic (Prohibited Paths)

- No if-ladder over `KernelKind`.

## Depth

DEPTH DEEP. Centralized, inspectable MSL shader catalog.

## Grill Log

- **Q:** What threadgroup width aligns with Apple Silicon SIMD groups?
  **A:** Multiples of 32 (256 threads for elementwise/softmax/norm, 16x16=256 for tiled GEMM). _Rationale:_ Apple GPU SIMD-group width is 32 threads. _Rejected:_ arbitrary non-multiple widths. **RESOLVED**

## Referenced by

[[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]
