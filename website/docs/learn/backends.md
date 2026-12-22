---
title: "Backends"
description: "The CPU backend, the Metal and Accelerate backend, how to build the native library, and the mode order with fallback."
level: "background"
---

# Backends

The package runs its numerical kernels on two kinds of backend. The CPU backend runs on every supported operating system. The Metal and Accelerate backend uses the Apple Silicon GPU and the Accelerate framework, and it is available on macOS only.

## CPU backend

The CPU backend is [Kit.Cpu](../api/compute-cpu/). It runs dense reductions, elementwise maps, and matrix products over packed 64-bit SIMD lanes from `Std.Lanes`. The worker count is checked at configuration time and must be between 1 and 256. Continuous integration runs the CPU path on `ubuntu-24.04`, `macos-14`, and `windows-latest`.

## Metal and Accelerate backend

The Metal backend is [Kit.Metal](../api/compute-metal/). It uses `MPSMatrixMultiplication` and SIMD-group compute shaders written in Metal Shading Language, called through Pudu's `foreign` interface. The Accelerate path calls `cblas_dgemm` for matrix products, and the `vDSP` and `vvexp` functions for softmax. Units declare this backend for macOS only.

Resident weights are a key part of the speed. A weight matrix is uploaded to device memory once and reused, which removes the largest transfer cost for repeated inference. The [measurements](measurements.md) page shows the effect.

## Build the native library

The Metal and Accelerate calls go through a small native library. Build it once from a checkout of the repository, on macOS:

```bash
bash native/metal/build.sh
```

The script does the following, as written in `native/metal/build.sh`:

- If `xcrun -sdk macosx metal --version` succeeds, it compiles `kernels.metal` into `kit_kernels.metallib`.
- It builds `libkit_metal.dylib` from `kit_metal.m` with the Metal, MetalPerformanceShaders, Accelerate, and Foundation frameworks.
- It prints a `Built` line for each file it writes.

The script calls `xcrun` and `clang`, so it needs the macOS developer tools. This site does not show the output of the build. The build writes into `native/metal/` in the checkout.

## Mode order and fallback

`Kit.Metal.Backend.Metal` selects one execution mode when it is created. The detection checks these modes in order:

| Order | Mode | Chosen when | Work it runs |
| --- | --- | --- | --- |
| 1 | `NativeGpu` | The GPU is available | Large matrix products and resident FP16 or FP32 weights run on the Metal GPU. Small products run in FP64 on AMX through `cblas_dgemm`. |
| 2 | `AccelerateAmx` | The GPU is not available and Accelerate is | Accelerate-based operations run in place of the GPU path, for example `cblas_dgemm` for matrix products. |
| 3 | `ReferenceSimulation` | Neither is available | The reference path runs instead. |

When the native library or a GPU is unavailable, for example inside a sandbox, on Linux, or on Windows, execution falls back to the next mode with no change to your code. Under `NativeGpu`, matrix products below an empirical threshold of 33,554,432 multiply-adds run on AMX, and larger products run on the GPU.

For a run that must use the GPU, call `withStrictGpu()`. It disables the hybrid dispatch and refuses any fallback, so an unavailable GPU is reported as an error.

GPU access is blocked inside macOS sandboxes, so run hardware tests in a normal user session.
