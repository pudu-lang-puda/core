---
title: "Measurements"
description: "Timings of the CPU kernels, the Apple GPU, and two pretrained models, with their conditions, how to read them, and how to repeat them."
level: "background"
---

# Measurements

This page reports the timings and agreement checks of the package on one machine, with the commands that produce them. Every figure was measured again for this page, and each was taken in two runs.

## Conditions

The machine is an Apple M1 with 8 GB of unified memory, on AC power. The CPU kernel timings in Table A are the median of 15 samples. Each sample repeats its workload enough times to be long against the clock, and one sample runs first to warm the caches. The CPU kernels operate on float32 values. The largest difference is the largest absolute difference between a result and the reference result it is compared with.

## CPU kernels

Table A compares the same program run by the interpreter and built with `--native`. The workloads, inputs, and sample counts are the same in both columns. The program is `tools/Measure.pudu`.

| Workload | `pudu run` | `--native` |
|---|---:|---:|
| add, 4,096 elements | 0.147 ms | 0.043 ms |
| multiply, 4,096 elements | 0.147 ms | 0.046 ms |
| exp, 4,096 elements | 3.47 ms | 0.275 ms |
| softmax, 64 × 64 | 5.25 ms | 0.366 ms |
| matmul, 64 × 64 | 1.86 ms | 0.056 ms |
| matmul, 128 × 128 | 7.92 ms | 0.197 ms |
| matmul, 256 × 256 | 47.2 ms | 0.825 ms |
| matmul, 512 × 512 | 239 ms | 4.35 ms |
| matmul, [4, 576] × [576, 1536] | 3.14 ms | 0.142 ms |

On macOS a dense product calls the operating system's matrix routine, `cblas_dgemm` from Accelerate. On Linux and Windows the same product uses the `Std.Lanes` kernels. Those systems are not measured here.

## GPU against the CPU kernels

Table B compares the CPU kernels with the Apple GPU. Both sides are built with `--native`. The program is `tools/BenchMetalGpu.pudu`.

| Workload | CPU kernels | GPU, weights sent each call | GPU, weights resident in FP16 | Largest difference |
|---|---:|---:|---:|---:|
| matmul, 512 × 512 | 4.36 ms | 4.50 ms | 0.63 ms | 6.9e-6 |
| matmul, [4, 576] × [576, 49152] (SmolLM2 output layer) | 25.5 ms | 19.4 ms | 1.57 ms | 1.7e-6 |

The largest difference is between the CPU result and the GPU result when the weights are sent with each call. A resident call reads back only the index of the largest value of the result, so no difference is reported for that column.

## Command batching

Table C measures a block of six operations on the GPU. The program is `tools/QualifyMetalBackend.pudu`.

| Schedule | Time |
|---|---:|
| One command buffer for the six operations | 0.33 to 0.43 ms |
| A wait after each operation | 1.28 to 1.77 ms |

The largest difference against the CPU result is 7.2e-7.

## Pretrained models on the GPU

Table D runs two pretrained models through `tools/QualifyMetalBackend.pudu` and `tools/RunQwen25Metal.pudu`.

| Model | Load | Prefill | Decoding | GPU operations | Agreement with the reference |
|---|---:|---:|---:|---:|---|
| SmolLM2-135M (30 layers, 134.5M parameters) | 0.49 to 0.56 s | 224 to 255 ms | 8.0 to 8.9 tokens/s (median token) | 452 | Same next token; logits with cosine similarity 1.0000000 |
| Qwen2.5-0.5B-Instruct (24 layers, 494M parameters) | 0.28 to 0.52 s | 186 to 221 ms for 15 tokens | 4.0 to 4.2 tokens/s | 2,312 | Answers "The capital of France is Paris." |

Two more checks passed on the same machine. The masked-token choice of BERT-Tiny equals the reference, with cosine similarity 0.9999999. The head class of MobileNetV2 equals the reference.

## How to read the tables

- Table A shows what `--native` gains for the same source. The gain is about 3 times for add and multiply, about 13 times for exp, 14 times for softmax, and between 22 and 57 times for the matrix products.
- Table B compares two kinds of work. The CPU column is the operating system's matrix routine, which is a tuned library, and the GPU works in half precision when the weights are resident. The two GPU columns differ mostly by the cost of moving the weights.
- Below 33,554,432 multiply-adds the Metal backend does not use the GPU. It calls the Accelerate routine through its native library instead. This takes about twice the time of the CPU kernels for a 256 × 256 product (1.48 ms against 0.84 ms), because the CPU kernels call the same routine directly.
- Table D gives the decoding speed of each model. Those speeds hold for this machine and these models only.

## What the numbers do not say

The figures describe one machine at one time. Other programs sharing the machine change them, and the memory pressure of a busy system changes them more. Repeat the measurement under the conditions you care about before you rely on a number.

The page makes no comparison with other software. A figure here says how fast this package runs on this machine, and nothing about any other library or framework.

The distributed unit is not measured here. Nothing is qualified across several machines.

## Reproduce

Run the commands from the root of a checkout. The native library is found relative to the checkout, so the build of the library must come first. The Metal programs need a Mac with Apple Silicon.

The CPU kernels run in both modes:

```bash
pudu run tools/Measure.pudu
pudu build tools/Measure.pudu --native -o measure
./measure
```

Build the native library once:

```bash
bash native/metal/build.sh
```

Then build and run the GPU programs in the same form:

```bash
pudu build tools/BenchMetalGpu.pudu --native -o bench-metal
./bench-metal
pudu build tools/QualifyMetalBackend.pudu --native -o qualify-metal
./qualify-metal
```

The model runs need model weights and reference files, which are not in the repository. GPU access is blocked inside macOS sandboxes, so run these programs in a normal user session.
