# @pudu-lang-puda/core

Native AI and machine learning ecosystem for Pudu: strided SIMD tensors, CPU + Apple Silicon Metal/MPS/AMX GPU backends, arbitrary-order autograd, neural networks, vectorized & Newton-Schulz optimizers, subword tokenizers, data engineering, bounded Safetensors, quantization (`Int8`/`Affine4`/`NF4`/`GPTQ`/`FP8`/`MXFP4`), training & transfer-learning infrastructure, frontier architectures (`Transformers`, `BERT`, `MobileNetV2`, `MLA`, `MoE`, `Mamba-2 SSD`, `Gated DeltaNet`, `Vision`, `Audio`, `Diffusion`/`Flow Matching`, `RL`), research ML (`Bayes`, `GCN`/`GAT`/`EGNN`, `SSL`, `MAML`, `EWC`, `Causal SCM`, `FNO`), continuous-batching inference, generic trait-keyed PEFT (`LoRA`/`QLoRA`), distributed collectives, and native agent orchestration.

All public APIs live under one module root: **`Kit`**. The design vault lives in [`wiki/`](wiki/00-INDEX.md).

## Install

```bash
pudu add @pudu-lang-puda/core
```

Requires Pudu `>=0.1.5 <0.2.0`.

### Enabling Apple Silicon Metal & AMX Acceleration (macOS)

On macOS Apple Silicon, compile the native Metal/MPS/Accelerate FFI library once:

```bash
bash native/metal/build.sh
```

`Kit.Metal.Backend.Metal` automatically detects `native/metal/libkit_metal.dylib` and dispatches via `const EXECUTION_FACTORY` (`NativeGpu` -> `AccelerateAmx` -> `ReferenceSimulation`) with zero code changes.

## Verified Apple M1 Performance (`pudu build --native`)

| Workload | Apple AMX / Resident FP16 Metal GPU | Native CPU (`Std.Lanes`) | Speedup | Parity |
|---|---:|---:|---:|---:|
| `matmul 64 x 64` | **`0.072 ms`** (`71.9 µs`) | `2.983 ms` | **`41.5x`** | `5.7e-8` |
| `matmul 128 x 128` | **`0.243 ms`** (`242.9 µs`) | `12.132 ms` | **`49.9x`** | `3.0e-8` |
| `matmul 256 x 256` | **`1.005 ms`** (`33.4 GF/s`) | `49.113 ms` | **`48.9x`** | `1.5e-8` |
| `matmul 512 x 512` (Resident FP16 GPU) | **`0.638 ms`** (`420.9 GF/s`) | `222.561 ms` | **`349.0x`** | `6.9e-6` |
| SmolLM2 FFN `[4, 576] @ [576, 1536]` | **`0.294 ms`** (`24.0 GF/s`) | `5.048 ms` | **`17.1x`** | `5.9e-8` |
| SmolLM2 49k LM Head `[4, 576] @ [576, 49152]` (Resident FP16 GPU) | **`1.988 ms`** (`113.9 GF/s`) | `161.810 ms` | **`81.4x`** | `1.7e-6` |

## Hardware Support & Current Limitations

- **Supported hardware today:**
  - **CPU (macOS & Linux):** Native ARM64/x86-64 vectorized execution over `Std.Lanes` (`pudu build --native`).
  - **Apple Silicon GPU & AMX (macOS):** Real `MTLCreateSystemDefaultDevice` Metal GPU (`MPSMatrixMultiplication`, resident FP16/FP32 unified-memory buffers, SIMD-group parallel MSL shaders for binary/unary/SwiGLU/softmax/RMSNorm/RoPE) + Apple Accelerate AMX (`cblas_dgemm`) via Pudu `foreign` FFI (`native/metal/kit_metal.m`).
- **Current limitations:**
  - **CUDA / NVIDIA GPUs are not yet supported.** Adding a `Kit.Cuda` backend follows the same isolated Layer-3 `foreign` FFI + `const EXECUTION_FACTORY` architecture (`libkit_cuda.so` over cuBLAS/cuDNN), and is deferred until it can be compiled and numerically qualified on real NVIDIA GPU hardware.
  - **Physical storage representation:** Logical `Float32`/`Float16`/`BFloat16`/`Int8` value sets and rounding are exact, while in-memory Pudu `Std.Lanes` storage uses `binary64` lanes (`2x` physical bytes for `F32`, `4x` for `BF16`). Resident GPU buffers store native `float16`/`float32` on device.
  - **Distributed transport:** `Kit.Distributed` implements `ProcessGrid`, collectives, TP/PP schedules, and gradient averaging locally; multi-node network transport (NCCL/RDMA/sockets) is not yet wired.

## Quickstart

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

## Runnable Examples, Training Projects & Benchmarks

```bash
pudu run examples/Quickstart.pudu               # Tensors, CPU backend, capabilities
pudu run examples/MiniLlmTrainAndGenerate.pudu  # BPE -> Transformer LM -> Checkpoint -> KV-cache decode
pudu run examples/IntactJepaGpt.pudu            # 4-slot INTACT-JEPA multimodal GPT + noisy vision OCR
pudu run examples/Project1ScratchLlm.pudu       # Data lineage -> BPE -> Muon LM -> JSON checkpoint -> Serving
pudu run examples/Project2MultimodalApp.pudu    # ViT + Audio stem + CLIP + Flow Matching + VectorStore
pudu run examples/Project3ProductionAgent.pudu  # AgentMemory + HITL workflow + Canary rollout + Drift PSI
pudu run examples/LoadAndGenerateFromDisk.pudu  # Disk Checkpoint & Safetensors save/load -> KV-cache decode
pudu run tools/Bench.pudu                       # Native kernel, MLA, Muon, quant, BPE, and Llama benchmarks
pudu build tools/BenchMetalGpu.pudu --native    # Live Apple Silicon Metal GPU + AMX qualification & benchmark
pudu run tools/TrainTinyGpt.pudu                # From-scratch GPT training + Ed25519 checkpoint resume parity
```

## Architecture & Units (`24` Active Units, Layers `0..15`)

Every unit is declared in [`units.toml`](units.toml) with strict downward layer dependencies and intra-unit folder tiers verified by `pudu run tools/Dag.pudu check`. Each folder under `src/Kit/` includes its own minimalist scientific `README.md`.

| Layer | Unit | Module | Status | Summary |
| --- | --- | --- | --- | --- |
| 0 | core | `Kit.Core` | active | Shared `Callback` aliases & `Combinators`, errors, dtypes, shapes, devices, precision, generic `HasValidator` |
| 0 | random | `Kit.Random` | active | Seeded, stateless SplitMix64 streams and Box–Muller Gaussians |
| 0 | metrics | `Kit.Metrics` | active | Counters, categorized memory ledgers, peak watermarks, trace events |
| 1 | tensor | `Kit.Tensor` | active | Strided tensors, views, 4-row blocked SIMD `matmul`/`matmulT`, Cholesky/LU/QR/eigh/svd, stats, FFT/log-mel, CSR sparse |
| 2 | compute | `Kit.Compute` | active | Backend contract, capability negotiation, graph fusion, caching memory pool |
| 3 | compute-cpu | `Kit.Cpu` | active | Native CPU backend over packed `binary64` SIMD lanes |
| 3 | compute-metal | `Kit.Metal` | active | Apple Silicon Metal GPU (`MPS` + SIMD MSL shaders) & Accelerate AMX backend via `foreign` FFI and `const EXECUTION_FACTORY` |
| 4 | autograd | `Kit.Autograd` | active | Arbitrary-order reverse AD (`concat`/`sliceAxis`), forward JVP, hooks, `noGrad`, remat, gradcheck |
| 5 | nn | `Kit.Nn` | active | Functional `Module`/`Store` (`emaUpdate`/`selectPrefix`), layers, attention, LSTM/GRU, losses |
| 5 | optim | `Kit.Optim` | active | 10 vectorized optimizers, Muon Newton-Schulz orthogonalization, clipping, LR schedules |
| 6 | tokenizers | `Kit.Tokenizers` | active | Byte-level BPE + trainer + 256-byte codec, WordPiece, Unigram Viterbi, batching |
| 6 | data | `Kit.Data` | active | `Dataset`, `StreamingDataset`, columnar tables, CSV/JSONL/Parquet, dedup, lineage, `FeatureStore` |
| 7 | safetensors | `Kit.Safetensors` | active | Bounded 100 MB headers, exact tiling, 8-byte LE binary wire headers, disk persistence (`F32`/`BF16`/`F16`) |
| 7 | quantization | `Kit.Quantization` | active | Int8, Affine4, NF4, double quant, GPTQ Hessian, blockwise FP8, OCP MXFP4 + Hadamard |
| 7 | models | `Kit.Models` | active | Config parsers, pinned manifests, key remapping, tied weights, `Verify`, Ed25519 `SignedRun`, checkpoints |
| 8 | training | `Kit.Training` | active | `Trainer` (`fit`/`resumeFit`), `FastLinear`, `Transfer`, `Qualification`, `Experiment` (`compareRuns`/`ucbSuggest`), `GradScaler` |
| 9 | arch | `Kit.Arch` | active | GPT/Llama/Mistral/Qwen2/Gemma/BERT/T5, `Trainable` LM, `MobileNet`, `ImagePreprocess`, MLA, MoE, SSD/DeltaNet, Vision, Audio, Diffusion/Flow, RL |
| 9 | research | `Kit.Research` | active | Bayes/ELBO, GCN/GAT/E(n)-EGNN, InfoNCE/MAE/DQN/SAC/MAML/EWC/Causal SCM, FNO1d |
| 10 | inference | `Kit.Inference` | active | KV-cache decode, paged prefix cache, chunked-prefill scheduler, pruning, distillation, drift, canary rollout |
| 11 | peft | `Kit.Peft` | active | Generic `ParameterAdapter` `Provider`, LoRA/QLoRA, explicit-gradient `Trainer` (`loraLinearGrad`/`loraCrossEntropyGrad`/`loraAdamWStep`), persistence |
| 12 | distributed | `Kit.Distributed` | active | `AllReduce`, `ringAllReduce`, `Broadcast`, `AllGather`, DP averaging, Column/Row TP, 1F1B |
| 13 | interop | `Kit.Interop` | active | GGUF v2/v3 header & `Q4_0` codec, portable graph IR validation, safe artifact bundle checks |
| 14 | apps | `Kit.Apps` | active | Dense `VectorStore`, RAG pipelines, `AgentMemory`, durable HITL multi-agent `WorkflowState` |
| 15 | entry | `Kit` | active | Package entry: `version`, `runtime`, `capabilities` |

## Development Gates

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

[Apache-2.0](LICENSE).
