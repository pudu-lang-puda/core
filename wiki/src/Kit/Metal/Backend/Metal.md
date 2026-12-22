---
type: module
path: "@root/src/Kit/Metal/Backend/Metal.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, backend, gpu]
aliases: [Metal, MetalBackend]
---

# Metal

> `@Kit.Metal.Backend.Metal`: Apple Silicon Metal GPU backend implementing `Kit.Compute.Contracts.Backend.Backend` with live `NativeGpu` FFI dispatch via [[Bridge]] (`MPSMatrixMultiplication` + compiled MSL compute shaders) and honest `ReferenceSimulation` fallback when no Metal GPU is accessible.

## Purpose

Provides the Apple Silicon Metal backend isolated in Layer 3. Implements the `Backend` trait with unified-memory zero-copy upload/download (tagging tensors with `Device{kind: Metal, ordinal: 0}`), Metal capability reporting (`vector: 32`, `Float16`, `BFloat16`, `Float32`, `Float64`, integer/bool dtypes), shader dispatch planning via `Kit.Metal.Shaders.Library`, and exact numerical parity with the CPU reference kernels.

## Interface

### Signatures

```pudu
export type ExecutionMode =
  | ReferenceSimulation
  | AccelerateAmx
  | NativeGpu
derives Show, Ord, Encode, Decode

export type Metal = { options: MetalOptions, device: Device, mode: ExecutionMode, strict: Bool } derives Show, Ord, Encode, Decode

export fn create(options: MetalOptions) -> Fallible[Metal]
export fn defaultDevice() -> Metal
export fn withMode(mode: ExecutionMode) -> Metal
export fn withStrictGpu() -> Metal
export fn executionMode(backend: &Metal) -> ExecutionMode
export fn hardwareInfo() -> Bridge.GpuHardwareInfo
export fn precisionContract(mode: ExecutionMode) -> PrecisionContract
export fn rmsNorm(backend: &Metal, input: &Tensor, weight: &Tensor, eps: Float64) -> Fallible[Tensor]
export fn layerNorm(backend: &Metal, input: &Tensor, gamma: &Tensor, beta: &Tensor, eps: Float64) -> Fallible[Tensor]
export fn l2NormRows(backend: &Metal, input: &Tensor) -> Fallible[Tensor]
export fn rope(backend: &Metal, input: &Tensor, posOffset: Int, theta: Float64) -> Fallible[Tensor]
```

### Dispatch Architecture

- `EXECUTION_FACTORY` maps each `ExecutionMode` to a kernel table from [[src/Kit/Metal/Backend/Kernels]]. No operation branches on the mode.
- `withStrictGpu()` sets `strict: true` and selects `NativeGpu`. A strict backend refuses a call it cannot run on the device.
- Products with `m * k * n` below 33554432 multiply-adds run Float32 on the host library. Larger products run on the device.
- Result precision follows the dtype of the result. A Float16, BFloat16, or Float32 result runs on the device. Other dtypes run on the host kernels in binary64, or are refused when strict. See [[src/Kit/Metal/Backend/Kernels]].
- `rope` works in every mode.

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Compute.Contracts.Backend`, `Kit.Core.Errors.Error`, `Kit.Core.Platform.Device`, `Kit.Core.Types.DType`, `Kit.Metal.Backend.Bridge`, `Kit.Metal.Backend.Kernels`, `Kit.Metal.Config.Options`, `Kit.Metal.Shaders.Library`, `Kit.Tensor.Ops.*`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `test/Kit/ComputeTest`.

## Algorithm

- Validates `MetalOptions` via `Options.checked`.
- `upload` and `download` perform unified-memory handoff by updating `tensor.device` between `Device{kind: Metal, ordinal: 0}` and `Devices.CPU` with zero buffer copy.
- All compute methods preserve the `Metal` device tag on output tensors.
- Host and reference results match the reference operation in their dtype. Device results in binary32 carry the precision of their dtype and are not exact against binary64.

## Negative Logic (Prohibited Paths)

- Never import `Kit.Cpu` (Layer 3 is isolated).
- Never claim support for `Complex64` or `Complex128` in `capability()`.

## Depth

DEPTH DEEP. Drop-in `Backend` adapter isolated from CPU.

## Grill Log

- **Q:** Does `upload` copy tensor lanes on Apple Silicon unified memory?
  **A:** No; unified memory shares storage between CPU and Metal, so `upload` and `download` re-tag `tensor.device` without copying lanes. _Rationale:_ matches Apple Silicon unified memory semantics. _Rejected:_ redundant buffer copies. **RESOLVED**
- **Q:** Does the result precision follow the execution mode or the dtype?
  **A:** The dtype. A device result is computed in binary32, so it is kept only for Float16, BFloat16, and Float32. Other dtypes run on the host kernels in binary64. _Rationale:_ the dtype of an answer must not depend on the hardware. _Rejected:_ labeling binary32 results as Float64. **RESOLVED**

## Referenced by

[[test/Kit/ComputeTest]] · [[seams/Backend]]
