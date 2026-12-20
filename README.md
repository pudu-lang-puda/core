# @pudu-lang-puda/core

Native AI and machine learning ecosystem for Pudu: strided SIMD tensors, CPU/Metal backends, arbitrary-order autograd, neural networks, vectorized & Newton-Schulz optimizers, subword tokenizers, data engineering, bounded Safetensors, quantization (Int8/Affine4/NF4/GPTQ/FP8/MXFP4), training infrastructure, frontier architectures (Transformers, MLA, MoE, Mamba-2 SSD, Gated DeltaNet, Vision, Audio, Diffusion/Flow Matching, RL), research ML (Bayes, GCN/GAT/EGNN, SSL, MAML, EWC, Causal SCM, FNO), continuous-batching inference, PEFT, distributed collectives, and native agent orchestration.

All public APIs live under one module root: **`Kit`**. The design vault lives in [`wiki/`](wiki/00-INDEX.md).

## Install

```bash
pudu add @pudu-lang-puda/core
```

Requires Pudu `>=0.1.5 <0.2.0`.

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

## Runnable Examples & Benchmarks

```bash
pudu run examples/Quickstart.pudu               # Tensors, CPU backend, capabilities
pudu run examples/MiniLlmTrainAndGenerate.pudu  # BPE -> Transformer LM -> Checkpoint -> KV-cache decode
pudu run examples/Project1ScratchLlm.pudu       # Data lineage -> BPE -> Muon LM -> JSON checkpoint -> Serving
pudu run examples/Project2MultimodalApp.pudu    # ViT + Audio stem + CLIP + Flow Matching + VectorStore
pudu run examples/Project3ProductionAgent.pudu  # AgentMemory + HITL workflow + Canary rollout + Drift PSI
pudu run examples/LoadAndGenerateFromDisk.pudu  # Disk Checkpoint & Safetensors save/load -> KV-cache decode
pudu run tools/Bench.pudu                       # Native kernel, MLA, Muon, quant, BPE, and Llama benchmarks
```

## Architecture & Units (`24` Active Units, Layers `0..15`)

Every unit is declared in [`units.toml`](units.toml) with strict downward layer dependencies and intra-unit folder tiers verified by `pudu run tools/Dag.pudu check`. Each folder under `src/Kit/` includes its own minimalist scientific `README.md`.

| Layer | Unit | Module | Status | Summary |
| --- | --- | --- | --- | --- |
| 0 | core | `Kit.Core` | active | Errors, dtypes, shapes, devices, precision, versions, generic `HasValidator` |
| 0 | random | `Kit.Random` | active | Seeded, stateless SplitMix64 streams and Box–Muller Gaussians |
| 0 | metrics | `Kit.Metrics` | active | Counters, categorized memory ledgers, peak watermarks, trace events |
| 1 | tensor | `Kit.Tensor` | active | Strided tensors, views, broadcasting, Cholesky/LU/QR/eigh/svd, stats, FFT/log-mel, CSR sparse |
| 2 | compute | `Kit.Compute` | active | Backend contract, capability negotiation, graph fusion, caching memory pool |
| 3 | compute-cpu | `Kit.Cpu` | active | Native CPU backend over packed `binary64` SIMD lanes |
| 3 | compute-metal | `Kit.Metal` | active | Apple Silicon Metal GPU backend with unified memory and MSL shader library |
| 4 | autograd | `Kit.Autograd` | active | Arbitrary-order reverse AD (`concat`/`sliceAxis`), forward JVP, hooks, `noGrad`, remat, gradcheck |
| 5 | nn | `Kit.Nn` | active | Functional `Module`/`Store` (`emaUpdate`/`selectPrefix`), layers, attention, LSTM/GRU, losses |
| 5 | optim | `Kit.Optim` | active | 10 vectorized optimizers, Muon Newton-Schulz orthogonalization, clipping, LR schedules |
| 6 | tokenizers | `Kit.Tokenizers` | active | Byte-level BPE + trainer + 256-byte codec, WordPiece, Unigram Viterbi, batching |
| 6 | data | `Kit.Data` | active | `Dataset`, `StreamingDataset`, columnar tables, CSV/JSONL/Parquet, dedup, lineage, `FeatureStore` |
| 7 | safetensors | `Kit.Safetensors` | active | Bounded 100 MB headers, exact tiling, 8-byte LE binary wire headers, disk persistence |
| 7 | quantization | `Kit.Quantization` | active | Int8, Affine4, NF4, double quant, GPTQ Hessian, blockwise FP8, OCP MXFP4 + Hadamard |
| 7 | models | `Kit.Models` | active | Config schemas, catalog, key remapping, tied weights, JSON & disk checkpoints |
| 8 | training | `Kit.Training` | active | `Trainer` loops, grad accumulation, `GradScaler`, early stopping, Experiment/UCB HPO/Eval harness |
| 9 | arch | `Kit.Arch` | active | GPT/Llama/Mistral/Qwen2/Gemma/BERT/T5, `Trainable` LM, MLA, MoE, SSD/DeltaNet, Vision, Audio, Diffusion/Flow, RL |
| 9 | research | `Kit.Research` | active | Bayes/ELBO, GCN/GAT/E(n)-EGNN, InfoNCE/MAE/DQN/SAC/MAML/EWC/Causal SCM, FNO1d |
| 10 | inference | `Kit.Inference` | active | KV-cache decode, paged prefix cache, chunked-prefill scheduler, pruning, distillation, drift, canary rollout |
| 11 | peft | `Kit.Peft` | active | LoRA and QLoRA adapters, base freezing, exact merge/unmerge parity, adapter persistence |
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
