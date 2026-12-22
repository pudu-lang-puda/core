---
type: architecture
tags: [architecture, compute, metal, abi, precision]
aliases: [Compute Backend Architecture]
---

# Native Compute Backend Architecture & Integration Specification

This document specifies the compute backend architecture, native C ABI contract, precision policy, and operator capability matrix for `@pudu-lang-puda/core`.

## 1. Execution Path

Higher-level models and training loops depend only on Layer-2 `Kit.Compute.Dispatch.Runtime`. Concrete hardware units live in isolated Layer-3 packages (`Kit.Cpu`, `Kit.Metal`) and never depend on each other:

```
Pudu program / Model (Layer 9: Kit.Arch.Language.RuntimeForward)
  -> Compute Runtime (Layer 2: Kit.Compute.Dispatch.Runtime)
  -> Backend Contract (Layer 2: Kit.Compute.Contracts.Backend)
  -> Hardware Backend (Layer 3: Kit.Cpu | Kit.Metal)
  -> Native C ABI (native/metal/kit_metal.m + native/metal/kernels.metal)
  -> Result Tensor + DispatchReport
```

## 2. Native C ABI Contract

`native/metal/libkit_metal.dylib` exposes a versioned, thread-safe C ABI consumed by Pudu `foreign` bindings in `Kit.Metal.Backend.Bridge` and `Kit.Metal.Backend.Context`:

- **ABI version check:** `kit_metal_abi_version()` must match `Bridge.EXPECTED_ABI_VERSION`, which is 3, before GPU dispatch is enabled. The library reports the version in `hardwareInfo()`.
- **Compiler flags:** kernels are compiled without fast math, because they rely on infinities and NaN.
- **Shader compilation:** MSL compute kernels live in `native/metal/kernels.metal`. `native/metal/build.sh` precompiles `kit_kernels.metallib` when the Metal toolchain is installed; otherwise `kit_metal.m` loads and compiles `kernels.metal` once into an immutable shared `KitMetalShared` device singleton.
- **Execution contexts:** `kit_metal_ctx_create(budgetBytes)` / `kit_metal_ctx_destroy(ctx)` create isolated, mutex-protected execution contexts, each owning its own `MTLCommandQueue`, staging buffers, MPS kernel cache, resident buffer table, and memory budget.
- **Generation-tagged handles:** Both context handles and device buffer handles carry generation counters so use-after-release and stale handles return `KIT_ERR_INVALID_HANDLE` (`-6`).
- **Overflow and alignment safety:** Every byte-size multiplication uses `__builtin_mul_overflow`, returning `KIT_ERR_OVERFLOW` (`-4`) on overflow. MPS matrix descriptors pad row-byte strides to 4-byte boundaries automatically so odd-width FP16 matrices execute cleanly.
- **Asynchronous command batching:** `kit_metal_batch_begin(ctx)` / `kit_metal_batch_commit_wait(ctx)` encode chained GPU-to-GPU operations (`devMatmul`, `devBinary`, `devUnary`, `devSwiglu`, `devRmsNorm`, `devSoftmax`) into a single `MTLCommandBuffer` without intermediate host synchronization. A read inside an open batch (`downloadTensor`, `gatherRow`, `matmulResidentTArgmax`) submits the recorded work first, and the batch stays open until `batchCommitWait`. Releasing a buffer inside a batch does not submit.

## 3. Precision Policy

| Mode | Input | Compute | Accumulator | Output | Max Abs Tol | Rel L2 Tol |
|---|---|---|---|---|---:|---:|
| `Fp64Reference` (CPU / Accelerate `cblas_dgemm`) | `Float64` | `Float64` | `Float64` | `Float64` | `1e-11` | `1e-11` |
| `Fp32Standard` (Metal MPS / MSL) | `Float32` | `Float32` | `Float32` | `Float32` | `1e-4` | `1e-4` |
| `Fp16Accelerated` (Metal resident MPS FP16) | `Float16` | `Float16` | `Float32` | `Float16` | `1e-2` | `5e-3` |
| `MixedPrecision` | `Float16` | `Float16` | `Float32` | `Float32` | `5e-3` | `2e-3` |

`AccelerateAmx` (`cblas_dgemm`) and `NativeGpu` (Metal MPS/MSL) expose distinct `PrecisionContract` values through `Metal.precisionContract(mode)`.

Precision follows the dtype of the result, not the execution mode alone:

- The device computes in binary32. Only Float16, BFloat16, and Float32 results run on the device.
- Other result dtypes run on the host kernels in binary64. A strict backend refuses them with `UnsupportedDType` (AI0201) instead.
- The result dtype is the one the reference operation answers. Division and real-valued functions of integers answer Float64.
- Host results are rounded onto their dtype.
- Products with fewer than 33554432 multiply-adds run Float32 on the host library.

## 4. Operator Capability & Verification Matrix

| Operator | Native Metal (`kernels.metal` / MPS) | Pudu Integration | Unit Test | Pretrained Model (SmolLM2-135M) |
|---|---|---|---|---|
| `matmul` / `matmulT` | MPS FP32/FP16 + Accelerate FP64 | `Backend` / `Runtime` / `Context` | Verified | Verified (`362+` ops) |
| `binary` (`add`, `sub`, `mul`, `div`, `max`, `min`) | `kit_ewise_binary` | `Backend` / `Runtime` / `Context` | Verified | Verified |
| `unary` (`neg`, `abs`, `sqrt`, `exp`, `tanh`, `sigmoid`, `relu`, `silu`, `gelu`) | `kit_ewise_unary` | `Backend` / `Runtime` / `Context` | Verified | Verified |
| `swiglu` | `kit_swiglu_f32` | `Backend` / `Runtime` / `Context` | Verified | Verified |
| `softmax` | `kit_softmax_rows` (SIMD-group) | `Backend` / `Runtime` / `Context` | Verified | Verified |
| `rmsNorm` | `kit_rmsnorm_rows` (SIMD-group) | `Backend` / `Runtime` / `Context` | Verified | Verified |
| `layerNorm` | `kit_layernorm_rows` (SIMD-group) | `Metal.layerNorm` | Verified | — |
| `reduce` (`sum`, `mean`, `max`, `min`) | `kit_reduce_rows` (SIMD-group) | `Backend.reduce` | Verified | — |
| `rope` (split-half) | `kit_rope_f32` | `Backend.rope` / `Runtime` | Verified | Verified |
| `sdpaCausal` (causal GQA) | `kit_sdpa_causal_f32` | `Backend.sdpaCausal` / `Runtime` | Verified | Verified |

## 5. Strict Mode and Diagnostics

- `Metal.withStrictGpu()` disables hybrid Accelerate routing and refuses unsupported operations (such as `compare` or rank-3+ `matmul`) with `UnsupportedOperation` instead of falling back to CPU. It also refuses a result dtype the device does not compute with `UnsupportedDType` (AI0201).
- `Kit.Compute.Dispatch.Diagnostics.DispatchReport` counts GPU, Accelerate, CPU, and fallback operations per forward pass. `Runtime.explainSelection` reports why a backend was chosen or refused.

## Referenced by

- [[00-INDEX]]
- [[architecture/LAYERS]]
- [[src/Kit/Compute/Contracts/Precision]]
- [[src/Kit/Compute/Memory/Residency]]
- [[src/Kit/Compute/Dispatch/Diagnostics]]
- [[src/Kit/Metal/Backend/Context]]
- [[src/Kit/Metal/Backend/Kernels]]
- [[src/Kit/Arch/Language/RuntimeForward]]
