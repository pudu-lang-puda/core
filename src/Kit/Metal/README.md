# `Kit.Metal`

**Layer 3 — Hardware Backends (Isolated, macOS)** · `Requires: core, tensor, compute`

> Apple Silicon Metal GPU (`MPSMatrixMultiplication` + SIMD-group MSL compute shaders) and Accelerate AMX (`cblas_dgemm`) backend wired through Pudu `foreign` FFI and `const EXECUTION_FACTORY` dispatch.

## Execution Model

Dispatches every `ExecutionMode` (`NativeGpu`, `AccelerateAmx`, `ReferenceSimulation`) through a zero-branch `const EXECUTION_FACTORY` table. Under `NativeGpu`, GEMMs below the empirical threshold (`33,554,432` multiply-adds) execute exact IEEE-754 `Float64` on Apple AMX (`cblas_dgemm`), while larger GEMMs and persistent GPU-resident FP16/FP32 weight handles execute on Apple Metal GPU via cached `MPSMatrixMultiplication` and SIMD-group (`simd_max`, `simd_sum`) MSL shaders (`elementwise`, `swiglu`, `softmax`, `rms_norm`, `rope`).

Build the native macOS FFI library with `bash native/metal/build.sh`.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Options` | Metal threadgroup, unified-memory budget, and precision options |
| `Schemas` | `Options` | Boundary validation schemas for `MetalOptions` |
| `Shaders` | `Library` | Embedded Metal Shading Language (MSL) compute kernel library |
| `Backend` | `Bridge` | Pudu `foreign` FFI bridge to `native/metal/libkit_metal.dylib` (resident buffers, MPS, AMX, MSL) |
| `Backend` | `Metal` | `Backend` implementation with `const EXECUTION_FACTORY` dispatch and `rmsNorm` |
