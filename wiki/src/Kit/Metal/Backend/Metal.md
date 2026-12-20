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

export type Metal = { options: MetalOptions, device: Device, mode: ExecutionMode } derives Show, Ord, Encode, Decode

export fn create(options: MetalOptions) -> Result[Metal, KitError]
export fn defaultDevice() -> Metal
export fn withMode(mode: ExecutionMode) -> Metal
export fn executionMode(backend: &Metal) -> ExecutionMode
export fn hardwareInfo() -> Bridge.GpuHardwareInfo
export fn rmsNorm(backend: &Metal, input: &Tensor, weight: &Tensor, eps: Float64) -> Result[Tensor, KitError]
```

### Dispatch Architecture

- Every `ExecutionMode` dispatches through a single `const EXECUTION_FACTORY: Map[ExecutionMode, ModeDispatch]` table (`REF_DISPATCH`, `AMX_DISPATCH`, `GPU_DISPATCH`) with zero `if self.mode == ...` branches in `impl Backend for Metal`.
- `NativeGpu` uses hybrid Apple Silicon routing (`m * k * n < 262144` -> Apple Accelerate AMX `cblas_dgemm` exact FP64; `>= 262144` -> Metal `MPSMatrixMultiplication` GPU).

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Compute.Contracts.Backend`, `Kit.Core.Errors.Error`, `Kit.Core.Platform.Device`, `Kit.Core.Types.DType`, `Kit.Metal.Config.Options`, `Kit.Metal.Shaders.Library`, `Kit.Tensor.Ops.*`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `test/Kit/ComputeTest`.

## Algorithm

- Validates `MetalOptions` via `Options.checked`.
- `upload` and `download` perform unified-memory handoff by updating `tensor.device` between `Device{kind: Metal, ordinal: 0}` and `Devices.CPU` with zero buffer copy.
- All compute methods preserve the `Metal` device tag on output tensors and compute exact reference-parity results.

## Negative Logic (Prohibited Paths)

- Never import `Kit.Cpu` (Layer 3 is isolated).
- Never claim support for `Complex64` or `Complex128` in `capability()`.

## Depth

DEPTH DEEP. Drop-in `Backend` adapter isolated from CPU.

## Grill Log

- **Q:** Does `upload` copy tensor lanes on Apple Silicon unified memory?
  **A:** No; unified memory shares storage between CPU and Metal, so `upload` and `download` re-tag `tensor.device` without copying lanes. _Rationale:_ matches Apple Silicon unified memory semantics. _Rejected:_ redundant buffer copies. **RESOLVED**

## Referenced by

[[test/Kit/ComputeTest]] · [[seams/Backend]]
