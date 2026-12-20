---
type: module
path: "@root/src/Kit/Metal/Backend/Bridge.pudu"
fidelity: Active
subsystem: "[[Compute]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, ffi, gpu, mps, accelerate]
aliases: [MetalBridge, Kit.Metal.Backend.Bridge]
---

# Bridge (Metal Backend FFI)

> `@Kit.Metal.Backend.Bridge`: Pudu `foreign` FFI bridge into `native/metal/libkit_metal.dylib` for real Apple Silicon Metal GPU device discovery, unified-memory buffer reuse, `MPSMatrixMultiplication`, and compiled MSL compute shaders.

## Purpose

Connects `Kit.Metal.Backend.Metal` to the native macOS Metal + MetalPerformanceShaders + Accelerate C ABI library (`native/metal/kit_metal.m`). Guards all `foreign` calls behind `Std.Darwin.isAvailable()` and dylib presence so non-macOS or sandboxed CI hosts degrade cleanly to `available() == false`.

## Interface

```pudu
export type GpuHardwareInfo = {
  available: Bool,
  workingSetBytes: Int,
  unifiedMemory: Bool,
  maxThreadsPerGroup: Int
} derives Show, Ord, Encode, Decode

export fn hardwareInfo() -> GpuHardwareInfo
export fn isAccelerateAvailable() -> Bool
export fn isGpuAvailable() -> Bool
export fn amxMatmulF64(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int) -> Result[Lanes.Lanes, KitError]
export fn matmulGpu(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int) -> Result[Lanes.Lanes, KitError]
export fn binaryGpu(opCode: Int, left: &Lanes.Lanes, right: &Lanes.Lanes) -> Result[Lanes.Lanes, KitError]
export fn unaryGpu(opCode: Int, input: &Lanes.Lanes) -> Result[Lanes.Lanes, KitError]
export fn softmaxRowsGpu(input: &Lanes.Lanes, rows: Int, cols: Int) -> Result[Lanes.Lanes, KitError]
export fn rmsNormRowsGpu(input: &Lanes.Lanes, weight: &Lanes.Lanes, rows: Int, cols: Int, eps: Float64) -> Result[Lanes.Lanes, KitError]
```

## Grill Log

- **Q:** How does the bridge move tensor data between Pudu `Std.Lanes` and Apple Silicon Metal buffers without per-element loops?
  **A:** Input lanes pass directly as `Bytes` (`Lanes.toBytes`) into `kit_metal.m`, which converts `double -> float` into persistent `MTLResourceStorageModeShared` buffers via hardware-vectorized `vDSP_vdpsp`. After `MTLCommandBuffer.waitUntilCompleted`, `vDSP_vspdp` writes results to a persistent `double*` staging buffer and `Std.Sys.Native.ptrCopyToU8` copies the result back in one native `memcpy`. **Status:** RESOLVED
- **Q:** What happens on Linux CI or inside a sandbox where `MTLCreateSystemDefaultDevice()` is unavailable?
  **A:** `isGpuAvailable()` checks `Std.Darwin.isAvailable()`, `Fs.exists("native/metal/libkit_metal.dylib")`, and `kit_metal_available() == 1`. When false, `Metal` reports `ExecutionMode.ReferenceSimulation` honestly and never claims GPU execution. **Status:** RESOLVED

## Referenced by
[[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]

## Resident GPU weights

`uploadResident` and `releaseResident` manage FP16/FP32 shared-memory weight handles. `matmulResidentGpu` and `matmulResidentArgmaxGpu` multiply against them without re-uploading weights. `swigluGpu` and `ropeGpu` expose the fused compute shaders.
