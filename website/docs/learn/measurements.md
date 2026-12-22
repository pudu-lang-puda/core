---
title: "Measurements"
description: "The published benchmark table for the Apple Silicon backend and the CPU baseline, with its conditions, notes, and how to reproduce it."
level: "background"
---

# Measurements

This page reproduces the measurement table from the repository README, with the conditions under which it was taken. The figures are as published there. They were not measured again for this page.

## Conditions

The table was measured on an Apple M1 with 8 GB of unified memory, using `pudu build --native`. The CPU baseline is the `Std.Lanes` implementation in `Kit.Tensor`. Parity is the maximum absolute difference between the accelerated output and the baseline output. The table shows `exact` where the README reports no difference. In the rows where the README gives no baseline, the baseline cell reads `n/a`, where the README uses a dash.

## Table

| Workload | Accelerated | CPU baseline | Ratio | Parity |
|---|---:|---:|---:|---:|
| elementwise add / mul 4096 (`Std.Lanes`, `--native`) | 0.0046 ms | 0.0526 ms (interp) | 11.3 | exact |
| LayerNorm 64 × 64 (`Std.Lanes`, `--native`) | 0.071 ms | 35.32 ms (interp) | 500.3 | exact |
| softmax 64 × 64 (`vDSP` + `vvexp`, `--native`) | 0.073 ms | 9.79 ms (interp) | 134.3 | exact |
| matmul 64 × 64 (AMX `cblas_dgemm`) | 0.072 ms | 2.983 ms | 41.5 | 5.7e-8 |
| matmul 128 × 128 | 0.243 ms | 12.132 ms | 49.9 | 3.0e-8 |
| matmul 256 × 256 | 1.005 ms | 49.113 ms | 48.9 | 1.5e-8 |
| matmul 512 × 512, resident FP16 | 0.638 ms | 222.561 ms | 349.0 | 6.9e-6 |
| SmolLM2 FFN, [4, 576] × [576, 1536] | 0.294 ms | 5.048 ms | 17.1 | 5.9e-8 |
| SmolLM2 LM head, [4, 576] × [576, 49152], resident FP16 | 1.988 ms | 161.810 ms | 81.4 | 1.7e-6 |
| 6-op FFN block (batched GPU command buffer vs per-op sync) | 0.396 ms | 1.719 ms | 4.3 | 7.7e-7 |
| SmolLM2-135M (30 layers, 134.5M params) through `RuntimeForward` | 573 ms prefill / 3.22 tok/s | n/a | n/a | cos 0.9999999, exact next token |
| Qwen2.5-0.5B-Instruct (24 layers, 494M params, batched FP16 GPU) | 846 ms load / 3.89 tok/s | n/a | n/a | 2,312 GPU ops, exact decode |

## Notes on interpretation

- "Resident" means the weight matrix is uploaded to device memory once and reused, which removes the dominant transfer cost for repeated inference.
- Matrix multiplication, transposed matrix multiplication, elementwise operations, reductions, softmax, RMSNorm, LayerNorm, SwiGLU, and split-half RoPE run on the Metal GPU. The `RuntimeForward` path dispatches 362 operators across all 30 layers of SmolLM2-135M, with zero fallback events.
- Independent execution contexts (`Kit.Metal.Backend.Context`) isolate command queues, staging buffers, and resident memory budgets. They support asynchronous command batching with `batchBegin` and `batchCommitWait`.
- Small matrices go to the Accelerate FP64 path, and large ones go to the GPU. The threshold was found by measurement. `withStrictGpu()` disables this hybrid dispatch and refuses any fallback.

## Reproduce

Build and run the qualification and benchmark programs from a checkout, on a Mac with Apple Silicon and the native library built as described in [Backends](backends.md):

```bash
pudu build tools/BenchMetalGpu.pudu --native
pudu build tools/QualifyMetalBackend.pudu --native
```

The CPU kernel benchmarks run without the native build:

```bash
pudu run tools/Bench.pudu
```

GPU access is blocked in macOS sandboxes, so run the hardware benchmarks in a normal user session. Timings depend on the machine, its load, and its memory pressure, so compare your results with the table under the same conditions.
