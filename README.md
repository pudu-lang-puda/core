# @pudu-lang-puda/core

Native AI and machine learning for Pudu: tensors, compute backends, differentiation, neural networks, data, models, training, and inference. The package is written in Pudu, with one module root, `Kit`.

The repository's design vault lives in [`wiki/`](wiki/00-INDEX.md). Read it before changing code.

## Install

Add the package to `pudu.toml` and install it:

```bash
pudu add @pudu-lang-puda/core
```

The package requires Pudu `>=0.1.5 <0.2.0`.

## Usage

```pudu
/** @Examples.Quickstart — the package entry, tensor creation, and a matrix product through the CPU kernels */
module Quickstart

import Std.Io as Io
import Kit
import Kit.Core.Types.DType as Dtypes
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor as Tensors

/// Builds an identity and a 2x2 matrix, multiplies them, and prints the release and the result description.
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

The same program lives in `examples/Quickstart.pudu`; CI runs every example.

## Units

The package is divided into units declared in [`units.toml`](units.toml). Layers run from 0 to 15, and a unit depends only on lower layers.

| Layer | Unit | Module | Status | Summary |
| --- | --- | --- | --- | --- |
| 0 | core | `Kit.Core` | active | Errors, dtypes, shapes, devices, precision, versions, generic validation |
| 0 | random | `Kit.Random` | active | Seeded, reproducible random streams |
| 0 | metrics | `Kit.Metrics` | active | Counters, memory accounting by category, trace events |
| 1 | tensor | `Kit.Tensor` | active | Strided tensors, views, broadcasting, linalg decompositions, stats, FFT/signal, CSR sparse |
| 2 | compute | `Kit.Compute` | active | Backend contract, capability negotiation, execution graph fusion, caching memory pool |
| 3 | compute-cpu | `Kit.Cpu` | active | Native CPU backend over packed binary64 lanes |
| 3 | compute-metal | `Kit.Metal` | active | Apple Silicon Metal GPU backend with unified memory and MSL kernels |
| 4 | autograd | `Kit.Autograd` | active | Reverse-mode tape AD, forward-mode JVP, hooks, no-grad, checkpointing, gradcheck |
| 5 | nn | `Kit.Nn` | active | Modules, layers, parameters, state dictionaries, losses, attention, recurrence |
| 5 | optim | `Kit.Optim` | active | Vectorized optimizers, parameter groups, schedulers, gradient clipping |
| 6 | tokenizers | `Kit.Tokenizers` | active | Byte-level BPE, WordPiece, Unigram tokenizers, normalizers, batching |
| 6 | data | `Kit.Data` | active | Datasets, index views, loaders, columnar tables, CSV/JSONL/Parquet, preprocessing |
| 7 | safetensors | `Kit.Safetensors` | active | Safetensors reading and writing with 100 MB bounded headers and exact tiling |
| 7 | quantization | `Kit.Quantization` | active | Int8 symmetric, Affine 4-bit, NF4 normal-quantile, double quantization, quantized matmul |
| 7 | models | `Kit.Models` | active | Model config schemas, artifact catalog, key remapping, tied weights, checkpoints |
| 8 | training | `Kit.Training` | active | Trainer loops, gradient accumulation, dynamic GradScaler, early stopping, eval metrics |
| 9 | arch | `Kit.Arch` | active | Transformer families (GPT, Llama, Mistral, Qwen2, Gemma, BERT, T5), Vision, Audio, CLIP, Diffusion, RL |
| 10 | inference | `Kit.Inference` | active | Autoregressive prefill/decode, KV prefix cache, constrained sampling, beam search, speculative decoding |
| 11 | peft | `Kit.Peft` | active | LoRA and QLoRA adapters, base freezing, merge/unmerge parity, adapter persistence |
| 12 | distributed | `Kit.Distributed` | active | Collectives (AllReduce/Broadcast/AllGather), DP averaging, Column/Row TP, 1F1B schedules |
| 13 | interop | `Kit.Interop` | active | GGUF v2/v3 header & Q4_0 codec, portable graph IR validation, safe bundle verification |
| 14 | apps | `Kit.Apps` | active | Dense vector retrieval, text-generation & RAG pipelines, tool-using agent loops |
| 15 | entry | `Kit` | active | Version, default runtime, capability report |

## Development

Run the gates before opening a pull request. They match the continuous integration workflow.

```bash
pudu check $(find src test tools examples -name '*.pudu')
pudu fmt --check src test tools examples
pudu lint src test tools examples
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
pudu run examples/Quickstart.pudu
```

Contributions go through `feature/<issue>-<slug>` branches into `dev`. See [CONTRIBUTING.md](CONTRIBUTING.md). Security reports follow [SECURITY.md](SECURITY.md). Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

[Apache-2.0](LICENSE).
