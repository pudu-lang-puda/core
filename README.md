# @pudu-lang-puda/core

A numerical computing and machine learning library written in Pudu. It provides strided tensors, reverse- and forward-mode differentiation, neural network modules, optimizers, tokenizers, data pipelines, model serialization, quantization, training, inference, and parameter-efficient fine-tuning, together with CPU and Apple Silicon execution backends.

All public interfaces are exposed under the `Kit` module root. Design records and per-module specifications are kept in [`wiki/`](wiki/00-INDEX.md).

## 1. Installation

```bash
pudu install @pudu-lang-puda/core
```

Requires Pudu `>=0.1.5 <0.2.0`.

### 1.1 Apple Silicon acceleration (optional)

The Metal and Accelerate backend calls a small native library through Pudu's `foreign` interface. Build it once on macOS:

```bash
bash native/metal/build.sh
```

At run time `Kit.Metal.Backend.Metal` selects an execution mode from a constant factory table, in order of preference: `NativeGpu`, `AccelerateAmx`, `ReferenceSimulation`. When the library or a GPU is unavailable, for example inside a sandbox, on Linux, or on Windows, execution falls back to the next mode without code changes. `Kit.Core.Platform.Host` provides runtime OS, CPU architecture, and SIMD feature probing across macOS, Linux, Windows, and BSD hosts.

## 2. Measurements

Measured on an Apple M1 (8 GB unified memory), on AC power, in two runs. Table A is the median of 15 samples of float32 CPU kernels, with the same program run by `pudu run` and built with `--native` (`tools/Measure.pudu`). Table B compares the CPU kernels with the Apple GPU, both built with `--native` (`tools/BenchMetalGpu.pudu`).

**Table A: CPU kernels, float32**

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

**Table B: CPU kernels against the Apple GPU, both `--native`**

| Workload | CPU kernels | GPU, weights sent each call | GPU, weights resident in FP16 | Largest difference |
|---|---:|---:|---:|---:|
| matmul, 512 × 512 | 4.36 ms | 4.50 ms | 0.63 ms | 6.9e-6 |
| matmul, [4, 576] × [576, 49152] (SmolLM2 output layer) | 25.5 ms | 19.4 ms | 1.57 ms | 1.7e-6 |

Table C: a block of six GPU operations takes 0.33 to 0.43 ms in one command buffer and 1.28 to 1.77 ms with a wait after each, about 4 times (`tools/QualifyMetalBackend.pudu`, largest difference 7.2e-7).

Table D: pretrained models on the GPU (`tools/QualifyMetalBackend.pudu` and `tools/RunQwen25Metal.pudu`).

| Model | Load | Prefill | Decoding | GPU operations | Agreement |
|---|---:|---:|---:|---:|---|
| SmolLM2-135M (30 layers, 134.5M params) | 0.49 to 0.56 s | 224 to 255 ms | 8.0 to 8.9 tokens/s | 452 | Same next token; logits cosine 1.0000000 |
| Qwen2.5-0.5B-Instruct (24 layers, 494M params) | 0.28 to 0.52 s | 186 to 221 ms (15 tokens) | 4.0 to 4.2 tokens/s | 2,312 | Answers "The capital of France is Paris." |

BERT-Tiny's masked-token choice equals the reference (cosine 0.9999999), and MobileNetV2's head class equals the reference.

Notes on interpretation:

- "Resident" means the weight matrix is uploaded to device memory once and reused. The difference between the two GPU columns in Table B is mostly the cost of moving the weights.
- Below 33,554,432 multiply-adds the Metal backend calls the Accelerate routine through its native library instead of the GPU. For a 256 × 256 product that takes 1.48 ms, against 0.84 ms for the CPU kernels, which call the same routine directly.
- On macOS a dense CPU product calls `cblas_dgemm` from Accelerate. On Linux and Windows it uses the `Std.Lanes` kernels, which are not measured here.
- The figures are for this machine and load. Other work on the machine changes them, and no comparison with other software is made.

Reproduce with `pudu run tools/Measure.pudu`, or `pudu build tools/Measure.pudu --native -o measure` then `./measure`. After `bash native/metal/build.sh`, build the GPU programs the same way, from the root of the checkout. The model runs also need model weights and reference files that are not in the repository. GPU access is blocked in macOS sandboxes, so run these in a normal user session.

## 3. Scope and limitations

Supported execution targets:

- CPU on macOS, Linux, and Windows, through vectorized `Std.Lanes` kernels (verified in CI on `ubuntu-24.04`, `macos-15`, and `windows-latest`).
- Apple Silicon GPU and AMX/vDSP on macOS, through `native/metal/kit_metal.m` and `Kit.Metal.Backend.AccelerateOps`.

Known limitations:

- **No CUDA support.** NVIDIA GPUs are not supported. A CUDA backend would follow the same structure as the Metal one (an isolated foreign-function library selected through a constant factory table) and requires access to NVIDIA hardware for numerical qualification.
- **Storage width.** Reduced-precision types (`Float32`, `Float16`, `BFloat16`, `Int8`) are rounded exactly to their value sets, while default host tensors are held in 64-bit lanes. Compact native-width packing is available through `Kit.Tensor.Storage.Physical`, and device-resident buffers use the native width.
- **Distributed execution.** Replicas and the tensor and pipeline parallel schedules run in one process. `Kit.Distributed.Process` runs collectives between processes on one machine, over sockets, with the same results as the in-process collectives. Nothing is qualified across several machines.
- **Scale.** The reference machine has 8 GB of memory; pretrained-model validation covers models up to ~5 × 10^8 parameters (`Qwen2.5-0.5B-Instruct`).

## 4. Quick start

```pudu
module Quickstart

import Std.Io as Io
import Kit
import Kit.Core.Types.DType as Dtypes
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor as Tensors

fn main() -> Int {
  let Ok(left) = Create.eye(2, Dtypes.Float32) else { return 1 }
  let Ok(right) = Create.arange(1.0, 5.0, 1.0, Dtypes.Float32) else { return 1 }
  let Ok(square) = Tensors.fromValues(&Tensors.values(&right), &[2, 2], Dtypes.Float32) else { return 1 }
  let Ok(product) = Linalg.matmul(&left, &square) else { return 1 }

  Io.writeLine("release " + Kit.version() + ", " + Kit.capabilities().length().toText() + " backend")
  Io.writeLine(Tensors.describe(&product))
  0
}
```

## 5. Examples and tools

```bash
pudu run examples/Quickstart.pudu               # tensors, CPU backend, capability query
pudu run examples/MiniLlmTrainAndGenerate.pudu  # BPE, Transformer LM, checkpoint, cached decoding
pudu run examples/IntactJepaGpt.pudu            # multimodal language model with a JEPA-style bridge
pudu run examples/Project1ScratchLlm.pudu       # data lineage, BPE, Muon training, serving
pudu run examples/Project2MultimodalApp.pudu    # ViT, audio stem, contrastive model, flow matching, vector store
pudu run examples/Project3ProductionAgent.pudu  # agent memory, human-in-the-loop workflow, canary rollout, drift
pudu run examples/LoadAndGenerateFromDisk.pudu  # checkpoint and Safetensors round trip, cached decoding
pudu run tools/Bench.pudu                       # kernel, attention, optimizer, quantization, tokenizer benchmarks
pudu build tools/BenchMetalGpu.pudu --native    # Metal and AMX qualification and benchmark
pudu run tools/TrainTinyGpt.pudu                # from-scratch training with checkpoint resume parity
```

Examples under `examples/` are illustrative programs and are not part of the public API.

## 6. Architecture

The package contains 26 units in 16 layers (0–15) across 1,279 verified dependency edges, declared in [`units.toml`](units.toml), and verified by 28 test suites (90 assertions). A unit may depend only on units in lower layers, and modules inside a unit may import only their own folder tier or a lower one. `pudu run tools/Dag.pudu check` verifies both rules, together with cycle freedom, against declared and observed imports. Each directory under `src/Kit/` has its own `README.md`.

| Layer | Unit | Module | Contents |
| --- | --- | --- | --- |
| 0 | core | `Kit.Core` | Function-type aliases and combinators (`Callback`, `Combinators`), errors, dtypes, shapes, devices, host OS/CPU probing (`Host`), runtime settings, precision, validation |
| 0 | random | `Kit.Random` | Seeded stateless SplitMix64 streams, Box–Muller sampling |
| 0 | metrics | `Kit.Metrics` | Counters, categorized memory ledgers, peak tracking, trace events |
| 1 | tensor | `Kit.Tensor` | Strided tensors, views and copy-views, strided buffer interchange, blocked SIMD matmul, Cholesky/LU/QR/LDL/eigh/SVD/polar/einsum, special functions, 1D/2D/3D/N-D FFT, CSR/COO/CSC/BSR/BSC/2:4 sparse, quantization surface, symbolic shape ops |
| 2 | compute | `Kit.Compute` | Backend contract, capability negotiation, graph fusion, pooled allocator |
| 3 | compute-cpu | `Kit.Cpu` | CPU backend over packed 64-bit SIMD lanes |
| 3 | compute-metal | `Kit.Metal` | Metal/MPS and Accelerate (`cblas_dgemm`, `vDSP`, `vvexp`) backend via `foreign`, mode selection by constant factory |
| 4 | autograd | `Kit.Autograd` | Higher-order reverse mode, forward mode (JVP/dual levels), custom function contexts, node metadata, post-accumulate hooks, execution/memory profiler, gradient checking |
| 5 | nn | `Kit.Nn` | Functional modules, parameter stores, containers, lifecycle hooks, spectral/weight parametrization, pruning, 1D/2D/3D conv/pool/norm, lazy modules, attention, Transformer/RNN stacks, losses |
| 5 | optim | `Kit.Optim` | Vectorized and functional optimizers (`SGD`–`AdamW`, `Muon`, `L-BFGS`, `Lion`, `LAMB`, `SWA`/`EMA`), lifecycle hooks, gradient clipping, learning-rate schedules |
| 6 | tokenizers | `Kit.Tokenizers` | Byte-level BPE with trainer, WordPiece, Unigram, batching |
| 6 | data | `Kit.Data` | Datasets, streaming, columnar tables, CSV/JSONL/Parquet, deduplication, lineage, feature store |
| 7 | safetensors | `Kit.Safetensors` | Bounded header parsing, tiling validation, binary wire format, file persistence |
| 7 | quantization | `Kit.Quantization` | Int8, 4-bit affine and NF4, GPTQ, blockwise FP8, MXFP4 with Hadamard rotation |
| 7 | classical | `Kit.Classical` | Linear and logistic models, trees, forests, boosting, neighbours, clusters, components, naive Bayes, scaling, encoding, folds and grid search |
| 7 | models | `Kit.Models` | Config parsers, pinned manifests, key remapping, tied weights, signed runs, checkpoints |
| 8 | training | `Kit.Training` | Trainer with resumption, transfer learning, loss scaling, qualification reports, experiment tracking |
| 9 | arch | `Kit.Arch` | GPT, Llama, Mistral, Qwen2, Gemma, BERT, T5, MobileNet, latent attention, MoE, SSD, DeltaNet, vision, audio, diffusion, RL |
| 9 | research | `Kit.Research` | Variational inference, distributions and bijective transforms, graph networks, self-supervised and meta-learning, continual learning, causal models, Fourier neural operators |
| 10 | inference | `Kit.Inference` | KV-cache decoding, prefix cache, chunked-prefill scheduling, pruning, distillation, drift detection |
| 11 | peft | `Kit.Peft` | Trait-keyed adapter provider, LoRA/QLoRA, analytical gradients, adapter persistence |
| 12 | distributed | `Kit.Distributed` | Collectives, data parallel averaging, tensor and pipeline parallel schedules (single process for the schedules; `Process` collectives over sockets on one machine) |
| 13 | interop | `Kit.Interop` | GGUF header and Q4_0 codec, portable graph validation, operator-schema and IR parser, artifact bundle checks |
| 14 | apps | `Kit.Apps` | Vector store, retrieval pipelines, agent memory, durable multi-agent workflows |
| 14 | serving | `Kit.Serving` | Completions and conversations over HTTP, whole or streamed, with a bounded desk, checked requests, and adapters merged into a copy of the weights |
| 15 | entry | `Kit` | `version`, `runtime`, `capabilities` |

## 7. Verification

Every change must pass the following before merging into `dev`:

```bash
pudu check $(find src test tools examples -name '*.pudu')
pudu fmt --check src test tools examples
pudu lint src test tools examples
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
```

Contributions target `dev`. See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## License

[Apache-2.0](LICENSE)
