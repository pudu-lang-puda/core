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
  abiVersion: Int,
  deviceName: Str,
  workingSetBytes: Int,
  unifiedMemory: Bool,
  maxThreadsPerGroup: Int
} derives Show, Ord, Encode, Decode

export fn hardwareInfo() -> GpuHardwareInfo
export fn isAccelerateAvailable() -> Bool
export fn isGpuAvailable() -> Bool
export fn amxMatmulF64(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int) -> Fallible[Lanes.Lanes]
export fn matmulGpu(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int) -> Fallible[Lanes.Lanes]
export fn binaryGpu(opCode: Int, left: &Lanes.Lanes, right: &Lanes.Lanes) -> Fallible[Lanes.Lanes]
export fn unaryGpu(opCode: Int, input: &Lanes.Lanes) -> Fallible[Lanes.Lanes]
export fn softmaxRowsGpu(input: &Lanes.Lanes, rows: Int, cols: Int) -> Fallible[Lanes.Lanes]
export fn rmsNormRowsGpu(input: &Lanes.Lanes, weight: &Lanes.Lanes, rows: Int, cols: Int, eps: Float64) -> Fallible[Lanes.Lanes]
/// Expected native C ABI version exported by `kit_metal_abi_version()`.
export const EXPECTED_ABI_VERSION: Int = 3
/// Resolves a native C ABI error code to a diagnostic message.
export fn errorMessage(code: Int) -> Str
/// Executes exact binary64 vector binary op (`0=add, 1=sub, 2=mul, 3=div`) via Apple Accelerate vDSP.
export fn vdspBinaryF64(opCode: Int, left: &Lanes.Lanes, right: &Lanes.Lanes) -> Fallible[Lanes.Lanes]
/// Executes exact binary64 GEMM (`left @ right` or `left @ right^T`) via Apple Accelerate `cblas_dgemm`.
export fn amxMatmulTF64(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int, transposeB: Bool) -> Fallible[Lanes.Lanes]
/// Executes FP32 MPS GEMM (`left @ right` or `left @ right^T`) on the Metal GPU.
export fn matmulTGpu(left: &Lanes.Lanes, right: &Lanes.Lanes, batches: Int, m: Int, k: Int, n: Int, transposeB: Bool) -> Fallible[Lanes.Lanes]
/// Executes SIMD-group fused row-wise LayerNorm (`weightBeta` = `[gamma; beta]` of length `2 * cols`) on the Metal GPU.
export fn layerNormRowsGpu(input: &Lanes.Lanes, weightBeta: &Lanes.Lanes, rows: Int, cols: Int, eps: Float64) -> Fallible[Lanes.Lanes]
/// Executes SIMD-group row reduction (`0=sum, 1=mean, 2=max, 3=min`) on the Metal GPU.
export fn reduceRowsGpu(opCode: Int, input: &Lanes.Lanes, rows: Int, cols: Int) -> Fallible[Lanes.Lanes]
/// Executes fused online-softmax causal Grouped-Query Attention (GQA) on the Metal GPU.
export fn sdpaCausalGpu(
  q: &Lanes.Lanes,
  kvPacked: &Lanes.Lanes,
  qLen: Int,
  kvLen: Int,
  numHeads: Int,
  numKvHeads: Int,
  headDim: Int,
  pastLen: Int,
  causal: Bool
) -> Fallible[Lanes.Lanes]
```

## Contract

- Every staged operand is counted against the dimensions of the call. An operand whose size does not match is refused with `ShapeMismatch`.
- The native ABI version is 3. `hardwareInfo()` reports it in `abiVersion`, together with the device name in `deviceName`.
- Kernels are compiled without fast math, because they rely on infinities and NaN.

## Grill Log

- **Q:** How does the bridge move tensor data between Pudu `Std.Lanes` and Apple Silicon Metal buffers without per-element loops?
  **A:** Input lanes pass directly as `Bytes` (`Lanes.toBytes`) into `kit_metal.m`, which converts `double -> float` into persistent `MTLResourceStorageModeShared` buffers via hardware-vectorized `vDSP_vdpsp`. After `MTLCommandBuffer.waitUntilCompleted`, `vDSP_vspdp` writes results to a persistent `double*` staging buffer and `Std.Sys.Native.ptrCopyToU8` copies the result back in one native `memcpy`. **Status:** RESOLVED
- **Q:** What happens on Linux CI or inside a sandbox where `MTLCreateSystemDefaultDevice()` is unavailable?
  **A:** `isGpuAvailable()` checks `Std.Darwin.isAvailable()`, `Fs.exists("native/metal/libkit_metal.dylib")`, and `kit_metal_available() == 1`. When false, `Metal` reports `ExecutionMode.ReferenceSimulation` honestly and never claims GPU execution. **Status:** RESOLVED

## Referenced by
[[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]

## Resident GPU weights

`uploadResident` and `releaseResident` manage FP16/FP32 shared-memory weight handles. `matmulResidentGpu` and `matmulResidentArgmaxGpu` multiply against them without re-uploading weights. A product of one half-precision row runs on the system's matrix-vector routine, as described in [[src/Kit/Metal/Backend/Context]]. `swigluGpu` and `ropeGpu` expose the fused compute shaders.
